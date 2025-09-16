//
//  IbanGenerator..swift
//  bankaViperClean
//
//  Created by MB-BTMC001 on 8.09.2025.
//


import Foundation

struct IbanGenerator {
    static func generateTRIban(accountSeed: String) -> String {
        let bank = "10999" // sahte banka kodu (MVP)
        let sep  = "0"
        let acct = String(padOrHashToDigits(accountSeed, length: 16))
        let bban = bank + sep + acct // 5 + 1 + 16 = 22 hane
        // Geçici IBAN: TR00 + BBAN -> check digits hesaplamak için
        let provisional = "TR00" + bban
        let check = mod97CheckDigits(provisional)
        return "TR" + check + bban
    }

    private static func padOrHashToDigits(_ seed: String, length: Int) -> String {
        // UID’yi sayısallaştır: ASCII -> digits, sonra mod ile 16 hane üret
        var nums = seed.unicodeScalars.map { Int($0.value) }
            .reduce(0) { ($0 * 131 + $1) % 1_000_000_000 }
        var s = String(nums)
        while s.count < length { s = "0" + s }
        if s.count > length { s = String(s.prefix(length)) }
        return s
    }

    private static func mod97CheckDigits(_ iban: String) -> String {
        // IBAN mod-97: ilk 4 karakteri sona at, harfleri 10..35’e çevir, %97
        let rotated = iban.dropFirst(4) + iban.prefix(4)
        let expanded = rotated.map { ch -> String in
            if let v = ch.asciiValue, ch.isLetter {
                return String(Int(v) - 55) // A=10
            }
            return String(ch)
        }.joined()

        var remainder = 0
        for c in expanded {
            if let d = c.wholeNumberValue {
                remainder = (remainder * 10 + d) % 97
            }
        }
        let check = 98 - remainder
        return check < 10 ? "0\(check)" : "\(check)"
    }
}
