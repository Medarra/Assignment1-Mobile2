//
//  PersistenceController.swift
//  Assignment1
//
//  Created by Student on 2026-12-11.
//

import CoreData
import Foundation

struct PersistenceController {
    static let shared = PersistenceController()
    
    let container: NSPersistentContainer
    
    init() {
        container = NSPersistentContainer(name: "StudyBuddy")
        
        container.loadPersistentStores { _, error in
            if let error = error {
                fatalError("Core Data Failed: \(error)")
            }
        }
    }
}
