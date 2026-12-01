//
//  UserSessionManager.swift
//  Final_Project
//
//  Created by uli on 1/12/2569 BE.
//

import Foundation

struct UserAccount: Codable {
    let displayName: String
    let identifier: String // อีเมลหรือชื่อผู้ใช้
    let password: String
}

struct AuthError: Error {
    let message: String
}

final class UserSessionManager {
    static let shared = UserSessionManager()
    private init() {}

    private let usersKey = "saved_user_accounts"
    private let rememberedIdentifierKey = "remembered_user_identifier"
    private let currentUserKey = "current_logged_in_user"

    // ดึงรายชื่อบัญชีที่สมัครไว้ในเครื่อง
    func getAllUsers() -> [UserAccount] {
        guard let data = UserDefaults.standard.data(forKey: usersKey),
              let users = try? JSONDecoder().decode([UserAccount].self, from: data) else {
            return []
        }
        return users
    }

    // บันทึกรายชื่อบัญชี
    private func saveUsers(_ users: [UserAccount]) {
        if let data = try? JSONEncoder().encode(users) {
            UserDefaults.standard.set(data, forKey: usersKey)
        }
    }

    // สมัครสมาชิกใหม่
    func register(displayName: String, identifier: String, password: String) -> Result<UserAccount, AuthError> {
        let trimmedName = displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedId = identifier.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        guard !trimmedName.isEmpty else {
            return .failure(AuthError(message: "กรุณากรอกชื่อที่แสดง"))
        }
        guard !trimmedId.isEmpty else {
            return .failure(AuthError(message: "กรุณากรอกอีเมลหรือชื่อผู้ใช้"))
        }
        guard password.count >= 4 else {
            return .failure(AuthError(message: "รหัสผ่านต้องมีอย่างน้อย 4 ตัวอักษร"))
        }

        var users = getAllUsers()
        if users.contains(where: { $0.identifier.lowercased() == trimmedId }) {
            return .failure(AuthError(message: "อีเมลหรือชื่อผู้ใช้นี้ถูกใช้งานแล้ว"))
        }

        let newUser = UserAccount(displayName: trimmedName, identifier: trimmedId, password: password)
        users.append(newUser)
        saveUsers(users)
        return .success(newUser)
    }

    // ตรวจสอบการเข้าสู่ระบบ
    func login(identifier: String, password: String, rememberMe: Bool) -> Result<UserAccount, AuthError> {
        let trimmedId = identifier.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        guard !trimmedId.isEmpty, !password.isEmpty else {
            return .failure(AuthError(message: "กรุณากรอกอีเมลหรือชื่อผู้ใช้ และรหัสผ่าน"))
        }

        let users = getAllUsers()
        guard let matchedUser = users.first(where: {
            $0.identifier.lowercased() == trimmedId && $0.password == password
        }) else {
            return .failure(AuthError(message: "อีเมล/ชื่อผู้ใช้ หรือรหัสผ่านไม่ถูกต้อง"))
        }

        setCurrentUser(matchedUser)

        if rememberMe {
            UserDefaults.standard.set(matchedUser.identifier, forKey: rememberedIdentifierKey)
        } else {
            UserDefaults.standard.removeObject(forKey: rememberedIdentifierKey)
        }

        return .success(matchedUser)
    }

    func setCurrentUser(_ user: UserAccount?) {
        if let user = user, let data = try? JSONEncoder().encode(user) {
            UserDefaults.standard.set(data, forKey: currentUserKey)
        } else {
            UserDefaults.standard.removeObject(forKey: currentUserKey)
        }
    }

    func getCurrentUser() -> UserAccount? {
        guard let data = UserDefaults.standard.data(forKey: currentUserKey),
              let user = try? JSONDecoder().decode(UserAccount.self, from: data) else {
            return nil
        }
        return user
    }

    func getRememberedIdentifier() -> String? {
        return UserDefaults.standard.string(forKey: rememberedIdentifierKey)
    }

    func logout() {
        setCurrentUser(nil)
    }
}
