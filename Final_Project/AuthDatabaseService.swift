//
//  AuthDatabaseService.swift
//  Final_Project
//
//  Created by uli on 1/12/2569 BE.
//

import Foundation
import SQLite

final class AuthDatabaseService {
    static let shared = AuthDatabaseService()
    private init() {}

    // 1. สมัครสมาชิก (INSERT ข้อมูลใหม่ลงตาราง)
    func signUp(displayName: String, identifier: String, password: String) throws {
        let db = try AppDatabase.open(readonly: false)

        let cleanName = displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanId = identifier.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        // เช็กว่ามีอีเมลหรือชื่อผู้ใช้นี้ในฐานข้อมูลหรือยัง
        let count: Int64 = try db.scalar(
            "SELECT COUNT(*) FROM register WHERE LOWER(identifier) = ?",
            cleanId
        ) as? Int64 ?? 0

        if count > 0 {
            throw NSError(
                domain: "AuthError",
                code: 1,
                userInfo: [NSLocalizedDescriptionKey: "อีเมลหรือชื่อผู้ใช้นี้ถูกใช้งานแล้ว"]
            )
        }

        // เพิ่มข้อมูลลงตาราง users
        try db.run(
            "INSERT INTO users (display_name, identifier, password) VALUES (?, ?, ?)",
            cleanName, cleanId, password
        )
    }

    // 2. เข้าสู่ระบบ (SELECT ตรวจข้อมูลผู้ใช้)
    func login(identifier: String, password: String) throws -> UserAccount {
        let db = try AppDatabase.open(readonly: true)
        let cleanId = identifier.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        let stmt = try db.prepare(
            "SELECT display_name, identifier, password FROM users WHERE LOWER(identifier) = ? AND password = ? LIMIT 1",
            cleanId, password
        )

        for row in stmt {
            let name = row[0] as? String ?? ""
            let id = row[1] as? String ?? ""
            let pass = row[2] as? String ?? ""
            return UserAccount(displayName: name, identifier: id, password: pass)
        }

        throw NSError(
            domain: "AuthError",
            code: 2,
            userInfo: [NSLocalizedDescriptionKey: "อีเมล/ชื่อผู้ใช้ หรือรหัสผ่านไม่ถูกต้อง"]
        )
    }
}
