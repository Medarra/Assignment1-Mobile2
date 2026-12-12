//
//  SessionDetailsViewController.swift
//  Assignment1
//
//  Created by Student on 2026-10-09.
//

import UIKit

class SessionDetailsViewController: UIViewController {

    var session: StudySession?
    @IBOutlet var detailsLabel: UILabel!
    @IBOutlet var topicLabel : UILabel!
    @IBOutlet var timeLabel : UILabel!
    @IBOutlet var dateLabel : UILabel!
    @IBOutlet var memberLabel : UILabel!
    @IBOutlet var locationLabel: UILabel!
    @IBOutlet var topicTitle : UILabel!
    @IBOutlet var timeTitle : UILabel!
    @IBOutlet var dateTitle : UILabel!
    @IBOutlet var memberTitle : UILabel!
    @IBOutlet var locationTitle: UILabel!

    override func viewDidLoad() {
        super.viewDidLoad()
    
        
        // Check that a session was received from the list view
        guard let selectedSession = session else {
            return
        }
        
        detailsLabel.text = NSLocalizedString("study_sessions_details", comment: "")
        topicTitle.text = NSLocalizedString("study_topic", comment: "")
        timeTitle.text = NSLocalizedString("study_time", comment: "")
        dateTitle.text = NSLocalizedString("study_date", comment: "")
        memberTitle.text = NSLocalizedString("study_members", comment: "")
        locationTitle.text = NSLocalizedString("study_location", comment: "")
        
        // Format date to put into string
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none

        let dateString = formatter.string(from: selectedSession.date)
        
        // Display session details
        topicLabel.text = selectedSession.topic
        timeLabel.text = selectedSession.time
        dateLabel.text = dateString
        memberLabel.text = selectedSession.members.joined(separator: ", ")
        
        // Display saved location or a default message
        if let savedLocation = selectedSession.location, !savedLocation.isEmpty{
            locationLabel.text = savedLocation
        }
        else{
            locationLabel.text = NSLocalizedString("no_location_selected", comment: "")
        }
    }
}
