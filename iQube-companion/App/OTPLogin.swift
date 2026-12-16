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
    }
    
    static func verifyOTP(phone: String, otp: String) async throws -> (userId: String, accessToken: String, refreshToken: String) {
        let verifyOTPUrl = URL(string: "https://tvsiqubeapi.tvsmotor.com/api/v3/userlogin/verifyloginotp")!

        var req = URLRequest(url: verifyOTPUrl)
        req.setValue("2", forHTTPHeaderField: "version")
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try JSONSerialization.data(withJSONObject: [
            "mobileNumber": phone,
            "OTP": otp,
            "AndroidToken": "",
            "iosToken": "",
            "DeviceType": "Android",
            "PublicKey": "MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEA8acJXXpqL0ZHo3XWz/oKAjulHIw9xUXqsYKU60CB3QxUSXyaTQbhCVGgh6xWTON20wpvgRNUOAP5E+xR7XiRw4dTmPnNi/tv2hUSWk10oBARKMnm2ZH5TUadrRHpfUnJ5BwOohamJRYHCBDEZ64bvDa7GIzsSnTTTRLGSIjyGYzBiD86U88gFYwSy1S4zvA+svSDuiS7RqyEa3ms2yT5gJDJtb9Vqpvi9PkLptbSe4xP3XdCihsTVt1N0KgMAu0xnSNFWQoVwNdVfKdHddcJirHTnDnhQku4/gfJxBYoFAUFWgUDdSrhrdLrzTrtu/KIagQ4p6iT6Jim8/3dUrjINwIDAQAB"
        ])
        
        let (data, _) = try await URLSession.shared.data(for: req)
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        
        guard
            let list = json?["Data"] as? [[String: Any]],
            let user = list.first,
            let userId = user["UserId"] as? Int,
            let accessToken = user["AccessToken"] as? String,
            let refreshToken = user["RefreshToken"] as? String
                else {
            throw URLError(.cannotParseResponse)
        }
        
        return (String(userId), accessToken, refreshToken)
    }
    static func getVehicleId(phone: String, userId: String, accessToken: String, refreshToken: String) async throws -> String {
        let getVechileIdURL = URL(string: "https://tvsiqubeapi.tvsmotor.com/api/v2/Vehicle/vehiclelistdetails?mobileNo=\(phone)")!

        var req = URLRequest(url: getVechileIdURL)
        req.setValue(userId, forHTTPHeaderField: "userid")
        req.setValue(accessToken, forHTTPHeaderField: "AccessToken")
        req.setValue(refreshToken, forHTTPHeaderField: "RefreshToken")
        req.httpMethod = "GET"

        let (data, _) = try await URLSession.shared.data(for: req)
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]

        guard
            let list = json?["Data"] as? [[String: Any]],
            let vehicle = list.first,
            let vehicleId = vehicle["UserVehicleId"] as? Int
                else {
            throw URLError(.cannotParseResponse)
        }

        return String(vehicleId)
    }
}
