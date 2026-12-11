//
//  SessionStore.swift
//  Assignment1
//
//  Created by Student on 2026-10-09.
//

import Foundation
import CoreData

class SessionStore {
    static let shared = SessionStore()
    
    private(set) var sessions : [StudySession] = []
    
    private init() {
        loadSessions()
    }
    
    private var context: NSManagedObjectContext {
        PersistenceController.shared.container.viewContext
    }
    
    func addSession(_ session: StudySession) {
        sessions.append(session)
        
        let entity = StudySessionEntity(context: context)
        
        entity.date = session.date
        entity.topic = session.topic
        entity.time = session.time
        entity.location = session.location
        entity.members = session.members as NSArray
        
        do {
            try context.save()
        } catch {
            print("Failed to save session: \(error)")
        }
    }
    
    func loadSessions() {
        let request: NSFetchRequest<StudySessionEntity> = StudySessionEntity.fetchRequest()
        
        do {
            let results = try context.fetch(request)
            
            sessions = results.map {
                StudySession(
                    date: $0.date ?? Date(),
                    topic: $0.topic ?? "",
                    time: $0.time ?? "",
                    members: $0.members as? [String] ?? [],
                    location: $0.location
                )
            }
        } catch {
            print("Failed to load sessions: \(error)")
        }
    }
    
    func session(at index: Int) -> StudySession {
        return sessions[index]
    }
}
