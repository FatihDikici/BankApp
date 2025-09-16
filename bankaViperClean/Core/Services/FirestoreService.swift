//
//  FirestoreService.swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 4.09.2025.
//

import Foundation
import FirebaseFirestore

struct AppUser: Codable{
    
    let uid:String
    let email: String
    var name: String?
    var iban: String?
    var defaultCurrency: String?
    var balance: Double?
}

enum TransactionType: String, Codable {
    case transferIn  = "transfer_in"
    case transferOut = "transfer_out"
    case billPayment = "bill_payment"
    case cardSpend   = "card_spend"
}

struct TransactionEntity: Codable{
    
     let  id: String
     let title: String
     let category: String?
     let amount: Double
     let currency: String
     let date: Date
     let type: TransactionType
}

protocol FirestoreServiceProtocol{
    
    func saveUser(_ user: AppUser,completion: @escaping (Error?) -> Void)
    func fetchUser(uid: String, completion: @escaping(Result<AppUser,Error>) -> Void)
    func fetchRecentTransaction(uid: String,limit: Int, completion: @escaping (Result<[TransactionEntity],Error>) -> Void)
   
    
    
    func fetchBills(uid:String,completion: @escaping (Result<[BillEntity],Error>) -> Void)
    func addBill(uid:String,bill: BillEntity, completion: @escaping (Error?) -> Void)
    func deleteBill(uid: String, billId:String,completion: @escaping (Error?) -> Void)
    func payBill(uid: String, bill: BillEntity, amount: Double, completion: @escaping (Result<Void, Error>) -> Void)
    func depositMoney(uid: String, amount: Double, currency: String, completion: @escaping (Result<Void, Error>) -> Void)
    
    
    func allocateIbanIfNeeded(uid: String,completion: @escaping(Result<String,Error>) -> Void)
    func resolveUid(byIban iban:String,completion:@escaping(Result<String,Error>) -> Void)
    func createTransfer(senderUid: String, receiverIban: String, amount: Double, currency: String, note: String?, completion: @escaping (Result<Void, Error>) -> Void)
    
}
class FirestoreService: FirestoreServiceProtocol{
    
    let db = Firestore.firestore()
    
    func saveUser(_ user: AppUser, completion: @escaping (Error?) -> Void) {
        
        do{
            let data = try JSONEncoder().encode(user)
            let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] ?? [:]
            db.collection("users").document(user.uid).setData(json, completion: completion)
        }catch{
            completion(error)
        }
    }
    
    func fetchUser(uid: String, completion: @escaping (Result<AppUser, Error>) -> Void) {
        
        db.collection("users").document(uid).getDocument { snap, error in
            if let error = error {
                completion(.failure(error)); return
            }
            guard let d = snap?.data() else {
                completion(.failure(NSError(domain: "Firestore", code: 404, userInfo: [NSLocalizedDescriptionKey: "User doc not found"])))
                return
            }
            do{
                let data  = try JSONSerialization.data(withJSONObject: d,options: [])
                let user = try JSONDecoder().decode(AppUser.self, from: data)
                completion(.success(user))
            }catch{
                completion(.failure(error))
            }
        }
    }
}

extension FirestoreService{
    func fetchRecentTransaction(uid: String, limit: Int,completion: @escaping (Result<[TransactionEntity], Error>) -> Void) {
        db.collection("users").document(uid).collection("transactions")
          .order(by: "date", descending: true)
          .limit(to: limit)
          .getDocuments { snap, error in

            if let error = error as NSError? {
                print("TX fetch error:", error.code, error.localizedDescription)
                completion(.failure(error)); return
            }
            guard let docs = snap?.documents else { completion(.success([])); return }
            print("TX fetch count:", docs.count)

              let items: [TransactionEntity] = docs.compactMap { d in
                  let data = d.data()

                  let amount: Double? = {
                      if let v = data["amount"] as? Double { return v }
                      if let v = data["amount"] as? Int { return Double(v) }
                      if let v = data["amount"] as? NSNumber { return v.doubleValue }
                      if let s = data["amount"] as? String {
                          let normalized = s.replacingOccurrences(of: ",", with: ".")
                          return Double(normalized)
                      }
                      return nil
                  }()

                  let date: Date? = {
                      if let ts = data["date"] as? Timestamp { return ts.dateValue() }
                      if let secs = data["date"] as? TimeInterval { return Date(timeIntervalSince1970: secs) }
                      if let ms = data["date"] as? Int { return Date(timeIntervalSince1970: TimeInterval(ms)/1000.0) }
                      return nil
                  }()

                  guard
                      let title = data["title"] as? String,
                      let amountVal = amount,
                      let currency = data["currency"] as? String,
                      let typeStrRaw = data["type"] as? String,
                      let dateVal = date
                  else {
                      print("Skip \(d.documentID): field/type mismatch ->", data)
                      return nil
                  }

                  let typeKey = typeStrRaw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
                  let type = TransactionType(rawValue: typeKey) ?? .cardSpend

                  return TransactionEntity(
                      id: d.documentID,
                      title: title,
                      category: data["category"] as? String,
                      amount: amountVal,
                      currency: currency,
                      date: dateVal,
                      type: type
                  )
              }
              
            completion(.success(items))
        }
    }
}
    
extension FirestoreService {
    func createTransfer(senderUid: String, receiverIban: String, amount: Double, currency: String, note: String?, completion: @escaping (Result<Void, Error>) -> Void) {
        guard amount > 0 else {
            completion(.failure(NSError(domain: "Transfer", code: 400,
                                        userInfo: [NSLocalizedDescriptionKey: "Tutar 0'dan büyük olmalı"])))
            return
        }
        self.resolveUid(byIban: receiverIban) { [weak self] resolveResult in
            guard let self = self else { return }

            switch resolveResult {
            case .failure(let error):
                completion(.failure(error))
                return
            case .success(let receiverUid):
                let senderRef = self.db.collection("users").document(senderUid)
                let receiverRef = self.db.collection("users").document(receiverUid)
                let senderTxRef = senderRef.collection("transactions").document()
                let receiverTxRef = receiverRef.collection("transactions").document()

                self.db.runTransaction({ (transaction, errorPointer) -> Any? in
                    // 1. Get sender's data
                    let senderSnap: DocumentSnapshot
                    do {
                        senderSnap = try transaction.getDocument(senderRef)
                    } catch let fetchErr as NSError {
                        errorPointer?.pointee = fetchErr
                        return nil
                    }

                    guard var senderBalance = senderSnap.data()?["balance"] as? Double else {
                        errorPointer?.pointee = NSError(domain: "Transfer", code: 404,
                                                        userInfo: [NSLocalizedDescriptionKey: "Gönderen bakiye bulunamadı"])
                        return nil
                    }

                    if senderBalance < amount {
                        errorPointer?.pointee = NSError(domain: "Transfer", code: 402,
                                                        userInfo: [NSLocalizedDescriptionKey: "Yetersiz bakiye"])
                        return nil
                    }

                    // 2. Get receiver's data
                    let receiverSnap: DocumentSnapshot
                    do {
                        receiverSnap = try transaction.getDocument(receiverRef)
                    } catch let fetchErr as NSError {
                        errorPointer?.pointee = fetchErr
                        return nil
                    }

                    guard var receiverBalance = receiverSnap.data()?["balance"] as? Double else {
                        errorPointer?.pointee = NSError(domain: "Transfer", code: 404,
                                                        userInfo: [NSLocalizedDescriptionKey: "Alıcı bakiye bulunamadı"])
                        return nil
                    }

                    senderBalance -= amount
                    receiverBalance += amount

                    transaction.updateData(["balance": senderBalance], forDocument: senderRef)
                    transaction.updateData(["balance": receiverBalance], forDocument: receiverRef)

                    let now = Timestamp(date: Date())

                    // 4. Create sender's transaction
                    let senderPayload: [String: Any] = [
                        "title": "Havale/EFT (Gönderilen)",
                        "category": note ?? "Transfer",
                        "amount": -amount,
                        "currency": currency,
                        "type": "transfer_out",
                        "date": now,
                        "toIban": receiverIban
                    ]
                    transaction.setData(senderPayload, forDocument: senderTxRef)

                    // 5. Create receiver's transaction
                    let receiverPayload: [String: Any] = [
                        "title": "Havale/EFT (Gelen)",
                        "category": note ?? "Transfer",
                        "amount": amount,
                        "currency": currency,
                        "type": "transfer_in",
                        "date": now,
                        "fromIban": senderSnap.data()?["iban"] as? String ?? ""
                    ]
                    transaction.setData(receiverPayload, forDocument: receiverTxRef)

                    return nil
                }, completion: { (_, error) in
                    if let error = error { completion(.failure(error)) }
                    else { completion(.success(())) }
                })
            }
        }
    }
}

extension FirestoreService {
    func fetchBills(uid: String, completion: @escaping (Result<[BillEntity], Error>) -> Void) {
        let col = db.collection("users").document(uid).collection("bills")
        col.getDocuments { snap, err in
            if let err = err { completion(.failure(err)); return }
            guard let docs = snap?.documents else { completion(.success([])); return }
            let items: [BillEntity] = docs.compactMap { d in
                let x = d.data()
                return BillEntity(
                    id: d.documentID,
                    provider: x["provider"] as? String ?? "",
                    subscriberNo: x["subscriberNo"] as? String ?? "",
                    nickname: x["nickname"] as? String,
                    lastAmount: (x["lastAmount"] as? NSNumber)?.doubleValue,
                    lastPaidAt: (x["lastPaidAt"] as? Timestamp)?.dateValue()
                )
            }
            completion(.success(items))
        }
    }

    func addBill(uid: String, bill: BillEntity, completion: @escaping (Error?) -> Void) {
        let ref = db.collection("users").document(uid).collection("bills").document()
        let payload: [String: Any] = [
            "provider": bill.provider,
            "subscriberNo": bill.subscriberNo,
            "nickname": bill.nickname as Any,
            "lastAmount": bill.lastAmount as Any,
            "lastPaidAt": bill.lastPaidAt != nil ? Timestamp(date: bill.lastPaidAt!) : NSNull()
        ]
        ref.setData(payload) { err in completion(err) }
    }

    func deleteBill(uid: String, billId: String, completion: @escaping (Error?) -> Void) {
        db.collection("users").document(uid).collection("bills").document(billId).delete(completion: completion)
    }

    func payBill(uid: String, bill: BillEntity, amount: Double, completion: @escaping (Result<Void, Error>) -> Void) {
        guard amount > 0 else {
            completion(.failure(NSError(domain: "Bill", code: 400, userInfo: [NSLocalizedDescriptionKey: "Tutar 0'dan büyük olmalı"])))
            return
        }

        let userRef = db.collection("users").document(uid)
        let txRef = userRef.collection("transactions").document()
        let billRef = userRef.collection("bills").document(bill.id)

        db.runTransaction({ (tx, errPtr) -> Any? in
            // 1) kullanıcı bakiyesi
            let userSnap: DocumentSnapshot
            do { userSnap = try tx.getDocument(userRef) }
            catch let e as NSError { errPtr?.pointee = e; return nil }

            guard let currency = (userSnap.data()?["defaultCurrency"] as? String) ?? "TRY" as String?,
                  let balNum = userSnap.data()?["balance"] as? NSNumber
            else {
                errPtr?.pointee = NSError(domain: "Bill", code: 404, userInfo: [NSLocalizedDescriptionKey: "Kullanıcı bilgisi eksik"])
                return nil
            }
            var balance = balNum.doubleValue
            if balance < amount {
                errPtr?.pointee = NSError(domain: "Bill", code: 402, userInfo: [NSLocalizedDescriptionKey: "Yetersiz bakiye"])
                return nil
            }

            balance -= amount
            tx.updateData(["balance": balance], forDocument: userRef)

            let now = Timestamp(date: Date())
            let txPayload: [String: Any] = [
                "title": "Fatura Ödeme - \(bill.provider)",
                "category": bill.nickname ?? "Fatura",
                "amount": -amount,
                "currency": currency,
                "type": "bill_payment",
                "date": now,
                "subscriberNo": bill.subscriberNo
            ]
            tx.setData(txPayload, forDocument: txRef)
            tx.updateData(["lastAmount": amount, "lastPaidAt": now], forDocument: billRef)

            return nil
        }, completion: { _, error in
            if let error = error { completion(.failure(error)) }
            else { completion(.success(())) }
        })
    }
}

extension FirestoreService {
    func allocateIbanIfNeeded(uid: String, completion: @escaping (Result<String, Error>) -> Void) {
        let userRef = db.collection("users").document(uid)

        db.runTransaction({ (tx, errPtr) -> Any? in
            let snap: DocumentSnapshot
            do { snap = try tx.getDocument(userRef) }
            catch let e as NSError { errPtr?.pointee = e; return nil }

            if let existing = snap.data()?["iban"] as? String, !existing.isEmpty {
                return existing
            }

            var tries = 0
            while tries < 5 {
                tries += 1
                let seed = uid + "-\(Int(Date().timeIntervalSince1970*1000))-\(tries)"
                let iban = IbanGenerator.generateTRIban(accountSeed: seed)

                let regRef = self.db.collection("iban_registry").document(iban)
                let regSnap: DocumentSnapshot
                do { regSnap = try tx.getDocument(regRef) }
                catch let e as NSError { errPtr?.pointee = e; return nil }

                if regSnap.exists {
                    continue
                } else {
                    tx.setData(["uid": uid], forDocument: regRef)
                    tx.updateData(["iban": iban], forDocument: userRef)
                    return iban
                }
            }

            errPtr?.pointee = NSError(domain: "IBAN", code: 409,
                                      userInfo: [NSLocalizedDescriptionKey: "IBAN üretimi başarısız"])
            return nil
        }, completion: { res, err in
            if let err = err { completion(.failure(err)) }
            else if let iban = res as? String { completion(.success(iban)) }
            else { completion(.failure(NSError(domain: "IBAN", code: -1))) }
        })
    }

    func resolveUid(byIban iban: String, completion: @escaping (Result<String, Error>) -> Void) {
        db.collection("iban_registry").document(iban).getDocument { snap, err in
            if let err = err { completion(.failure(err)); return }
            guard let uid = snap?.data()?["uid"] as? String else {
                completion(.failure(NSError(domain: "IBAN", code: 404,
                        userInfo: [NSLocalizedDescriptionKey: "IBAN bulunamadı"])))
                return
            }
            completion(.success(uid))
        }
    }
}

extension FirestoreService {
    func depositMoney(uid: String, amount: Double, currency: String, completion: @escaping (Result<Void, Error>) -> Void) {
        guard amount > 0 else {
            completion(.failure(NSError(domain: "Deposit", code: 400, userInfo: [NSLocalizedDescriptionKey: "Tutar 0'dan büyük olmalı"])))
            return
        }
        
        let userRef = db.collection("users").document(uid)
        let txRef = userRef.collection("transactions").document()
        
        db.runTransaction({ (transaction, errorPointer) -> Any? in
            let userSnap: DocumentSnapshot
            do {
                userSnap = try transaction.getDocument(userRef)
            } catch let fetchErr as NSError {
                errorPointer?.pointee = fetchErr
                return nil
            }
            
            var balance = (userSnap.data()?["balance"] as? NSNumber)?.doubleValue ?? 0.0
            balance += amount
            transaction.updateData(["balance": balance], forDocument: userRef)
            
            let payload: [String: Any] = [
                "title": "Para Yatırma",
                "category": "Deposit",
                "amount": amount,
                "currency": currency,
                "type": "transfer_in",
                "date": Timestamp(date: Date())
            ]
            transaction.setData(payload, forDocument: txRef)
            
            return nil
        }) { (_, error) in
            if let error = error { completion(.failure(error)) }
            else { completion(.success(())) }
        }
    }
    
}
