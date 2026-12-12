//
//  SessionListViewController.swift
//  Assignment1
//
//  Created by Student on 2026-10-09.
//

import UIKit

class SessionListViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    
    @IBOutlet var tableView : UITableView!
    @IBOutlet var tableLabel: UILabel!
    
    // Sorting options
    private enum SortOption {
        case original
        case date
        case subject
    }
    
    // Current sorting selection
    private var currentSort: SortOption = .original
    
    // Sessions in order displayed by sort
    private var sortedSessions: [StudySession] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.dataSource = self
        tableView.delegate = self
        
        tableLabel.text = NSLocalizedString("study_sessions", comment: "")
        
        setupSortMenu()
    }
    
    // Function to setup our session sort menu
    private func setupSortMenu() {
        // Create menu options and use weak self to not keep this entire viewcontroler alive
        let sortByDate = UIAction(title: "Date") { _ in
            self.currentSort = .date
            self.refreshSessions()
        }
        
        let sortBySubject = UIAction(title: "Subject") { _ in
            self.currentSort = .subject
            self.refreshSessions()
        }
        
        // Add the options to a menu
        let sortMenu = UIMenu(title: "Sort Sessions", children: [sortByDate, sortBySubject])
        
        // Add menu btn to nav bar
        let sortButton = UIBarButtonItem(title: "Sort", style: .plain, target: nil, action: nil)
        
        sortButton.menu = sortMenu
        navigationItem.rightBarButtonItem = sortButton
    }
    
    private func refreshSessions() {
        // Copy the sessions from data store
        sortedSessions = SessionStore.shared.sessions
        
        // Sort displayed sessions based on selected option -- Sorce used for .sort: https://www.hackingwithswift.com/example-code/arrays/how-to-sort-an-array-using-sort
        switch currentSort {
        case .original:
            break
        
        case .date:
            sortedSessions.sort { (firstSession, secondSession) in
                return firstSession.date < secondSession.date }
            
        case .subject:
            sortedSessions.sort { (firstSession, secondSession) in
                return firstSession.topic.localizedStandardCompare(secondSession.topic) == .orderedAscending
            }
        }
        
        // Refrsh table after changing order
        tableView.reloadData()
    }

    //Overriding so table updates when new session added.
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refreshSessions()
    }

    //Grabbing the Datax

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        //return SessionStore.shared.sessions.count
        return sortedSessions.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath)
        let session = sortedSessions[indexPath.row]

        cell.textLabel?.text = session.topic
        cell.detailTextLabel?.text = session.time

        return cell
    }
    
    //Navigating to the Session Details of a particular session.
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        let selectedSession = sortedSessions[indexPath.row]
        
        // Make sure detailsVC receives a value or return
        guard let detailsVC = storyboard?.instantiateViewController(withIdentifier: "SessionDetailsViewController") as? SessionDetailsViewController
        else {
            return
        }
        
        detailsVC.session = selectedSession
        navigationController?.pushViewController(detailsVC, animated: true)
    }
}
