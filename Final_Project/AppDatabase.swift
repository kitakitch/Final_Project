//
//  AppDatabase.swift
//  Final_Project
//
//  Created by uli on 1/12/2569 BE.
//

import Foundation
import SQLite

enum AppDatabase {
    private static let fileName = "DB Final"
    private static let fileExtension = "sqlite"

    static func open(readonly: Bool = false) throws -> Connection {
        let files = FileManager.default
        let support = try files.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        let database = support.appendingPathComponent("\(fileName).\(fileExtension)")

        if !files.fileExists(atPath: database.path) {
            guard let seed = Bundle.main.url(forResource: fileName, withExtension: fileExtension) else {
                throw CocoaError(.fileNoSuchFile)
            }
            try files.copyItem(at: seed, to: database)
        }

        return try Connection(database.path, readonly: readonly)
    }
}
