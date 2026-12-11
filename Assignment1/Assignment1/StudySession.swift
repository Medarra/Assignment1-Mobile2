//
//  StudySession.swift
//  Assignment1
//
//  Created by Student on 2026-10-09.
//

import Foundation

struct StudySession {
    var date: Date
    var topic: String
    var time: String
    var members: [String]
    var location: String?   //Holds address from Google REST API
}
