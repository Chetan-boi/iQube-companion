//
//  OTPLogin.swift
//  
//
//  Created by Chetan on 15/12/26.
//

import Foundation

enum OTPLogin {
    static func sendOTP(phone: String) async throws {
        let generateOTPUrl = URL(string: "https://tvsiqubeapi.tvsmotor.com/api/RegisterUser/GenerateOTP")!
        
        var req = URLRequest(url: generateOTPUrl)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try JSONSerialization.data(withJSONObject: [
            "Mobilenumber": phone,
            "Email": "",
            "CountryCode": 0,
            "otpLength": 6
        ])
        
        let (data, _) = try await URLSession.shared.data(for: req)
        print(String(data: data, encoding: .utf8) ?? "")
    }
}
