# How it works

The app needs four things from TVS to read your scooter's data: an access token, a refresh token, your user id and your vehicle id.

There are two ways to get this
1. Log in Using OTP:
    This is the same login the TVS app uses. The endpoints were found by decompiling the Android app with jadx. It makes three requests to the EV server, `tvsiqubeapi.tvsmotor.com`:

    1. `POST /api/RegisterUser/GenerateOTP` with `{"Mobilenumber", "Email": "", "CountryCode": 0, "otpLength": 6}`. TVS sends a 6-digit code by SMS.
    2. `POST /api/v3/userlogin/verifyloginotp` with the header `version: 2` and `{"mobileNumber", "OTP", "DeviceType": "Android", "PublicKey"}`. `PublicKey` is a base64 RSA public key. The reply's `Data[0]` has `UserId`, `AccessToken` and `RefreshToken`.
    3. `GET /api/v2/Vehicle/vehiclelistdetails?mobileNo=…` with `userid`, `AccessToken` and `RefreshToken` as headers. `Data[0].UserVehicleId` is the vehicle id.

2. Get Tokens, ID from your phone using ADB 
    The TVS Connect Android app prints the four values to the phone's system log every time its dashboard loads. The helper `scripts/get_token_session.sh` restarts the app over adb and watches the log until all four values show up.

## Getting the battery data
Once logged in, the data comes from two places:

1. **REST, the last saved reading.** `GET /api/home/getlatestdevicedata` with the `userVehicleid` and today's start and end time, plus the `AccessToken`, `RefreshToken` and `userid` headers. TVS returns the last reading it has, even when the scooter is asleep.
2. **WebSocket, live readings.** `GET /api/home/getframenoandp360token` returns a `p360ServiceToken` and the scooter's `frameNo` (VIN). The app connects to `wss://p360.tvsmotor.com/subscriptions` with that token and subscribes to a GraphQL query, `tvsmDeviceLiveTrackingV1(vin:)`. While the scooter is awake, TVS pushes a new reading about every 5 seconds.

The app only asks for the fields it needs: `soc` (battery %), `bat_a_soc` and `bat_b_soc` (each battery pack), `charging_status`, `time_to_charge_completion`, `odometer`, and `ev_range` (range in each riding mode). REST uses camelCase keys and the socket uses snake_case, so `TelemetryParser` normalises both into one `ScooterSnapshot`.

If TVS answers with a 401, the session has expired and the app asks you to log in again.

The app writes each update to a file called `snapshot.json`, and the widget just reads that file.
