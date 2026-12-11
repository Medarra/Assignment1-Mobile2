//
//  AddSessionViewController.swift
//  Assignment1
//
//  Created by Student on 2026-10-09.
//

import UIKit
import MapKit

//Decodeable structs matching Google Maps REST API JSON structure
struct GoogleGeocodeResponse: Decodable{
    let results: [GeocodeResult]
    let status: String
}

struct GeocodeResult: Decodable{
    let formatted_address: String
}

class AddSessionViewController: UIViewController, MKMapViewDelegate {
//Initialize all Fields for Manipulation
    @IBOutlet var topicField: UITextField!
    @IBOutlet var timeField: UITextField!
    @IBOutlet var membersField: UITextField!
    @IBOutlet var datePicker: UIDatePicker!
    @IBOutlet var topicLabel: UILabel!
    @IBOutlet var timeLabel: UILabel!
    @IBOutlet var memberLabel: UILabel!
    @IBOutlet var dateLabel: UILabel!
    @IBOutlet var saveButton: UIButton!
    @IBOutlet var locationLabel: UILabel!
    @IBOutlet var locationDisplayField: UITextField!
    @IBOutlet var mapView: MKMapView!
    
    //Variables
    private var selectedAddress: String?

    override func viewDidLoad() {
        super.viewDidLoad()
        
        //Connect map delegate
        mapView.delegate = self
        mapView.isZoomEnabled = true
        mapView.isScrollEnabled = true
        mapView.isUserInteractionEnabled = true
        
        //Long Press gesture to select location on map
        let longPressGesture = UILongPressGestureRecognizer(target: self, action: #selector(handleMapLongPress(_:)))
        longPressGesture.minimumPressDuration = 0.5
        mapView.addGestureRecognizer(longPressGesture)
        
        //Set localized values for labels and placeholders
        title = NSLocalizedString("add_session", comment: "")
        
        topicLabel.text = NSLocalizedString("topic", comment: "")
        topicField.placeholder = NSLocalizedString("topic_example", comment: "")
        
        timeLabel.text = NSLocalizedString("time", comment: "")
        timeField.placeholder = NSLocalizedString("time_example", comment: "")
        
        memberLabel.text = NSLocalizedString("members", comment: "")
        membersField.placeholder = NSLocalizedString("members_example", comment: "")
        
        dateLabel.text = NSLocalizedString("study_group_date", comment: "")
        
        //Localization setup for location labels
        locationLabel.text = NSLocalizedString("location", comment: "")
        locationDisplayField.placeholder = NSLocalizedString("select_location_map", comment: "")
        
        saveButton.setTitle((NSLocalizedString("save_session", comment: "")), for: .normal)
        
        //Default map focus
        let defaultCoordinates = CLLocationCoordinate2D(latitude: 43.390712, longitude: -80.405973)
        let mapRegion = MKCoordinateRegion(center: defaultCoordinates, span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05))
        mapView.setRegion(mapRegion, animated: false)
    }
    
    //Triggered when user long presses on the map
    @objc func handleMapLongPress(_ gestureRecognizer: UILongPressGestureRecognizer){
        guard gestureRecognizer.state == .began else {return}
        
        let touchPoint = gestureRecognizer.location(in: mapView)
        let coordinates = mapView.convert(touchPoint, toCoordinateFrom: mapView)
        
        //Place visual point on map
        mapView.removeAnnotations(mapView.annotations)
        let annotation = MKPointAnnotation()
        annotation.coordinate = coordinates
        annotation.title = NSLocalizedString("fetching_address", comment: "")
        mapView.addAnnotation(annotation)
        
        //Fetch human readable address string thru Google REST API
        fetchAddressFromGoogleREST(latitude: coordinates.latitude, longitude: coordinates.longitude, annotation: annotation)
    }
    
    //RESTful API call
    private func fetchAddressFromGoogleREST(latitude: Double, longitude: Double, annotation: MKPointAnnotation){
        var components = URLComponents()
        components.scheme = "https"
        components.host = "maps.googleapis.com"
        components.path = "/maps/api/geocode/json"
        
        let apiKey = "AIzaSyB1XNPiT4HIk_94MqFQSRfAhyAQhoDtuUo"
        let latLngValue = "\(latitude),\(longitude)"
        
        components.queryItems = [
            URLQueryItem(name: "latlng", value: latLngValue),
            URLQueryItem(name: "key", value: apiKey)
        ]
        
        guard let url = components.url else {return}
        
        print("DEBUG OUTGOING URL: \(url.absoluteString)")
        
        //Perform async data task
        let task = URLSession.shared.dataTask(with: url) {[weak self] data, response, error in
            guard let self = self, let data = data, error == nil else {return}
            
            do{
                //Parse returned data
                let decoder = JSONDecoder()
                let decodedResponse = try decoder.decode(GoogleGeocodeResponse.self, from: data)
                
                if decodedResponse.status == "OK", let firstAddress = decodedResponse.results.first?.formatted_address {
                    //Async jump back to main thread
                    DispatchQueue.main.async{
                        self.selectedAddress = firstAddress
                        self.locationDisplayField.text = firstAddress
                        annotation.title = firstAddress
                    }
                }
                else{
                    DispatchQueue.main.async{
                        annotation.title = NSLocalizedString("unknown_location", comment: "")
                    }
                }
            } catch{
                print("JSON Parsing Exception: \(error.localizedDescription)")
            }
        }
        task.resume()
    }
    
    // Action on Click of saveButton
    @IBAction func saveSession(_ sender: Any) {
        // Check if fields are empty
        guard let topic = topicField.text, !topic.isEmpty,
              let time = timeField.text, !time.isEmpty else {
            
            // Error message if it isn't filled in
            let alert = UIAlertController(
                title: NSLocalizedString("missing_info", comment: ""),
                message: NSLocalizedString("fill_fields", comment: ""),
                preferredStyle: .alert
            )
            //alert.addAction(UIAlertAction(title:"OK", style: .default))
            alert.addAction(UIAlertAction(
                title: NSLocalizedString("ok", comment: "Alert confirmation button"),
                style: .default
            ))
            present(alert, animated: true)
            return
        }
        
        // Grab list of members added in field
        let members = membersField.text?
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) } ?? []
        
        let session = StudySession(date: datePicker.date, topic: topic, time: time, members: members, location: selectedAddress)
        
        //Store data from session
        SessionStore.shared.addSession(session)
        
        navigationController?.popViewController(animated: true)
    }
    
    // Dismisses keyboard if clicked off of it.
    @IBAction func dismissKeyboard(_ sender: UITapGestureRecognizer){
        view.endEditing(true)
    }
    
    //MKMapViewDelegate Method
    func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView?{
        if annotation is MKUserLocation {return nil}
        
        let reuseID = "SessionLocationMarker"
        var annotationView = mapView.dequeueReusableAnnotationView(withIdentifier: reuseID) as? MKPinAnnotationView
        
        if annotationView == nil{
            annotationView = MKPinAnnotationView(annotation: annotation, reuseIdentifier: reuseID)
            annotationView?.canShowCallout = true
            annotationView?.pinTintColor = .red
        }
        else{
            annotationView?.annotation = annotation
        }
        return annotationView
    }
}
