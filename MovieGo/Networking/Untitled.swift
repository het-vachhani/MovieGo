//
//  Untitled.swift
//  MovieGo
//
//  Created by Mac on 18/11/25.
//

//
//  GeminiDemoViewController.swift
//  DemoApp
//

import UIKit

class GeminiDemoViewController: UIViewController, UITableViewDataSource, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var promptField: UITextField!
    @IBOutlet weak var imageView: UIImageView!
    
    let apiKey = "YOUR_API_KEY"
    var selectedImage: UIImage?
    
    // Store final JSON result as KEY → VALUE
    var resultDict: [String: String] = [:]
    
    // Fixed keys (must match JSON exactly)
    let keys = [
        "Name",
        "Manufacturer",
        "Country of Origin",
        "Vehicle Type",
        "Price",
        "Short info of vehicle",
        "Some interesting fact about it"
    ]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.dataSource = self
    }
    
    // ---------------------------
    // PICK IMAGE BUTTON
    // ---------------------------
    @IBAction func pickImageTapped(_ sender: UIButton) {
        let picker = UIImagePickerController()
        picker.delegate = self
        picker.sourceType = .photoLibrary
        self.present(picker, animated: true)
    }
    
    // Get selected image
    func imagePickerController(_ picker: UIImagePickerController,
                               didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        
        if let img = info[.originalImage] as? UIImage {
            selectedImage = img
            imageView.image = img
        }
        
        picker.dismiss(animated: true)
    }
    
    // ---------------------------
    // SEND PROMPT BUTTON
    // ---------------------------
    @IBAction func sendPromptTapped(_ sender: UIButton) {
        
        if selectedImage == nil { return }
        if promptField.text == nil { return }
        
        sendToGemini(prompt: promptField.text!, image: selectedImage!)
    }
    
    // ---------------------------
    // CALL GEMINI API
    // ---------------------------
    func sendToGemini(prompt: String, image: UIImage) {
        
        let urlString = "https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=\(apiKey)"
        let url = URL(string: urlString)
        if url == nil { return }
        
        // Convert image to Base64
        let imgData = image.jpegData(compressionQuality: 0.6)
        if imgData == nil { return }
        let base64Image = imgData!.base64EncodedString()
        
        // STRICT JSON PROMPT
        let strictPrompt =
        """
        You MUST respond only in valid JSON. No extra text.

        Use EXACTLY this format:

        {
          "Name": "",
          "Manufacturer": "",
          "Country of Origin": "",
          "Vehicle Type": "",
          "Price": "",
          "Short info of vehicle": "",
          "Some interesting fact about it": ""
        }

        Fill the values based on prompt and image.

        User prompt: \(prompt)
        """
        
        // Request body
        let body: [String: Any] = [
            "contents": [
                [
                    "parts": [
                        ["text": strictPrompt],
                        [
                            "inline_data": [
                                "mime_type": "image/jpeg",
                                "data": base64Image
                            ]
                        ]
                    ]
                ]
            ]
        ]
        
        let jsonData = try? JSONSerialization.data(withJSONObject: body)
        if jsonData == nil { return }
        
        // URLRequest
        var request = URLRequest(url: url!)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = jsonData
        
        // URLSession
        URLSession.shared.dataTask(with: request) { data, response, error in
            
            if error != nil { return }
            if data == nil { return }
            
            // Convert Data → String
            let responseText = String(data: data!, encoding: .utf8)
            if responseText == nil { return }
            
            // Extract model's text section
            let json = self.extractJSON(from: responseText!)
            if json == nil { return }
            
            // Convert JSON String → Dictionary
            let jsonData = json!.data(using: .utf8)
            if jsonData == nil { return }
            
            let parsed = try? JSONSerialization.jsonObject(with: jsonData!, options: []) as? [String: String]
            if parsed == nil { return }
            
            self.resultDict = parsed!
            
            DispatchQueue.main.async {
                self.tableView.reloadData()
            }
            
        }.resume()
    }
    
    // ---------------------------
    // Extract JSON from Gemini Response
    // ---------------------------
    func extractJSON(from text: String) -> String? {
        // Find first { and last }
        if let start = text.firstIndex(of: "{"),
           let end = text.lastIndex(of: "}") {
            let jsonRange = start...end
            return String(text[jsonRange])
        }
        return nil
    }
    
    // ---------------------------
    // TABLEVIEW
    // ---------------------------
    func tableView(_ tableView: UITableView,
                   numberOfRowsInSection section: Int) -> Int {
        return keys.count
    }
    
    func tableView(_ tableView: UITableView,
                   cellForRowAt indexPath: IndexPath)
    -> UITableViewCell {
        
        let cell = UITableViewCell(style: .subtitle, reuseIdentifier: "cell")
        
        let key = keys[indexPath.row]
        let value = resultDict[key] ?? ""
        
        cell.textLabel?.text = key
        cell.detailTextLabel?.text = value
        
        return cell
    }
}
