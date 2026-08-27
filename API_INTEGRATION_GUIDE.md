# Hotel Booking API Documentation
**For External Service Providers (Tour, Taxi, Restaurant Groups)**

Tourism Management System - Hotel Management (Group 6)

---

## ⚡ Quick Start - It's Simple!

**Just like how we book YOUR tours, you book OUR hotels with minimal fields!**

### Minimal Required Fields (Only 4!)
```json
{
  "hotel_id": 1,
  "room_id": 5,
  "check_in": "2025-01-15",
  "check_out": "2025-01-18"
}
```

**That's it!** No user registration, no complex forms, no mandatory guest details.

### Comparison

**How YOU collect tour bookings:**
- Tour ID ✅
- Date ✅
- Participants ✅

**How WE collect hotel bookings:**
- Hotel ID ✅
- Room ID ✅
- Check-in date ✅
- Check-out date ✅

**Same simplicity! Same pattern!**

---

## 🔑 API Authentication

### API Key
```
HOTEL_GROUP6_API_KEY_2024
```

### How to Authenticate
Include the API key in your request header:
```http
X-API-Key: HOTEL_GROUP6_API_KEY_2024
```

---

## 📌 Base URL

**Local Development:**
```
http://localhost/Webservice_project/api
```

**Production (InfinityFree):**
```
https://hotelmanagemt.infinityfreeapp.com/api
```

---

## 🏨 Create Hotel Booking

Book a hotel room for your customers without requiring them to register.

### Endpoint
```http
POST /bookings.php
```

### Headers
```http
Content-Type: application/json
X-API-Key: HOTEL_GROUP6_API_KEY_2024
```

### Request Body
```json
{
  "hotel_id": 1,
  "room_id": 5,
  "check_in": "2025-01-15",
  "check_out": "2025-01-18",
  "guests": 2,
  "guest_name": "John Doe",
  "guest_email": "john@example.com",
  "guest_phone": "+1234567890",
  "service_reference": "TOUR_12345",
  "special_requests": "Late check-in requested"
}
```

### Required Fields
| Field | Type | Description |
|-------|------|-------------|
| `hotel_id` | integer | Hotel ID (from hotels.php) |
| `room_id` | integer | Room ID (from available rooms) |
| `check_in` | string | Check-in date (YYYY-MM-DD) |
| `check_out` | string | Check-out date (YYYY-MM-DD) |

### ⚠️ Recommended Fields (For Guest Identification)

> **IMPORTANT:** Please include guest details so we can identify who the booking is for!
> Without these, bookings appear as "External Booking" in our admin panel.

| Field | Type | Description |
|-------|------|-------------|
| `guest_name` | string | **Send this!** Full name of the guest (e.g., "John Doe") |
| `guest_email` | string | **Send this!** Guest's email address |
| `guest_phone` | string | Guest's phone number |

### Optional Fields
| Field | Type | Default | Description |
|-------|------|---------|-------------|
| `guests` | integer | 1 | Number of guests |
| `service_reference` | string | null | Your booking/tour/ride ID for reference |
| `special_requests` | string | empty | Any special requests from guest |

### Success Response (201 Created)
```json
{
  "status": "success",
  "message": "Booking created successfully",
  "data": {
    "id": 42,
    "hotel_id": 1,
    "room_id": 5,
    "check_in": "2025-01-15",
    "check_out": "2025-01-18",
    "guests": 2,
    "guest_name": "John Doe",
    "guest_email": "john@example.com",
    "guest_phone": "+1234567890",
    "service_reference": "TOUR_12345",
    "total_price": 450.00,
    "status": "confirmed",
    "created_at": "2025-12-25T13:30:00Z",
    "hotel_name": "Grand Palace Hotel",
    "hotel_city": "Paris",
    "room_type_name": "Deluxe Suite"
  }
}
```

### Error Responses

#### 400 Bad Request - Missing Required Fields
```json
{
  "status": "error",
  "message": "Hotel ID, room ID, check-in and check-out dates are required"
}
```

#### 401 Unauthorized - Invalid API Key
```json
{
  "status": "error",
  "message": "Authentication required: Provide either user token (Authorization header) or API key (X-API-Key header)"
}
```

#### 409 Conflict - Room Not Available
```json
{
  "status": "error",
  "message": "Room is not available for the selected dates"
}
```

---

## 🏢 Get Available Hotels

### Endpoint
```http
GET /hotels.php
```

### Headers
```http
X-API-Key: HOTEL_GROUP6_API_KEY_2024
```

### Query Parameters
| Parameter | Type | Description |
|-----------|------|-------------|
| `city` | string | Filter by city |
| `country` | string | Filter by country |
| `min_stars` | integer | Minimum star rating (1-5) |

### Example Request
```http
GET /hotels.php?city=Paris&min_stars=4
X-API-Key: HOTEL_GROUP6_API_KEY_2024
```

### Response
```json
{
  "status": "success",
  "data": {
    "hotels": [
      {
        "id": 1,
        "name": "Grand Palace Hotel",
        "city": "Paris",
        "country": "France",
        "address": "123 Champs-Élysées",
        "phone": "+33 1 23 45 67 89",
        "email": "info@grandpalace.com",
        "stars": 5,
        "price": 150.00,
        "min_price": 150.00,
        "amenities": [
          {"id": 1, "name": "WiFi", "icon": "wifi"},
          {"id": 2, "name": "Pool", "icon": "water"}
        ],
        "amenity_names": ["WiFi", "Pool", "Spa", "Restaurant"],
        "description": "Luxury hotel in the heart of Paris",
        "image_url": "https://example.com/hotel.jpg"
      }
    ],
    "count": 1
  }
}
```

### ⚠️ Important: How to Display Hotels

| Field | Format | Use For |
|-------|--------|---------|
| `price` | `150.00` | **Use this!** Display price directly |
| `amenity_names` | `["WiFi", "Pool"]` | **Use this!** Simple string array for display |
| `amenities` | `[{id, name, icon}]` | Objects - need to access `.name` property |

**Example - Displaying Amenities:**
```javascript
// ❌ WRONG - Shows "[object Object]"
hotel.amenities

// ✅ CORRECT - Use amenity_names directly!
hotel.amenity_names.join(', ')  // → "WiFi, Pool, Spa"
```

---

## 🛏️ Get Available Rooms

### Endpoint
```http
GET /rooms.php
```

### Query Parameters
| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `hotel_id` | integer | Yes | Filter rooms by hotel |
| `check_in` | string | No | Check availability from date |
| `check_out` | string | No | Check availability to date |

### Example Request
```http
GET /rooms.php?hotel_id=1&check_in=2025-01-15&check_out=2025-01-18
X-API-Key: HOTEL_GROUP6_API_KEY_2024
```

### Response
```json
{
  "status": "success",
  "data": {
    "rooms": [
      {
        "id": 5,
        "hotel_id": 1,
        "room_number": "205",
        "room_type_id": 2,
        "room_type_name": "Deluxe Suite",
        "base_price": 150.00,
        "max_occupancy": 4,
        "is_available": true
      }
    ]
  }
}
```

---

## 📋 Integration Examples

### PHP Example
```php
<?php
$apiKey = 'HOTEL_GROUP6_API_KEY_2024';
$apiUrl = 'https://hotelmanagemt.infinityfreeapp.com/api/bookings.php';

// Complete booking with guest details (RECOMMENDED)
$bookingData = [
    'hotel_id' => 1,
    'room_id' => 5,
    'check_in' => '2025-01-15',
    'check_out' => '2025-01-18',
    'guests' => 2,
    // Include guest details so we know who booked!
    'guest_name' => 'John Doe',       // ← Send this!
    'guest_email' => 'john@example.com', // ← Send this!
    'guest_phone' => '+1234567890'
];

$ch = curl_init($apiUrl);
curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
curl_setopt($ch, CURLOPT_POST, true);
curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode($bookingData));
curl_setopt($ch, CURLOPT_HTTPHEADER, [
    'Content-Type: application/json',
    'X-API-Key: ' . $apiKey
]);

$response = curl_exec($ch);
$result = json_decode($response, true);

if ($result['status'] === 'success') {
    echo "Booking ID: " . $result['data']['id'];
} else {
    echo "Error: " . $result['message'];
}
curl_close($ch);
?>
```

### JavaScript Example
```javascript
const apiKey = 'HOTEL_GROUP6_API_KEY_2024';
const apiUrl = 'https://hotelmanagemt.infinityfreeapp.com/api/bookings.php';

// Complete booking with guest details (RECOMMENDED)
const bookingData = {
  hotel_id: 1,
  room_id: 5,
  check_in: '2025-01-15',
  check_out: '2025-01-18',
  guests: 2,
  // Include guest details so we know who booked!
  guest_name: 'John Doe',        // ← Send this!
  guest_email: 'john@example.com', // ← Send this!
  guest_phone: '+1234567890'
};

fetch(apiUrl, {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
    'X-API-Key': apiKey
  },
  body: JSON.stringify(bookingData)
})
.then(response => response.json())
.then(data => {
  if (data.status === 'success') {
    console.log('Booking ID:', data.data.id);
  } else {
    console.error('Error:', data.message);
  }
})
.catch(error => console.error('Network error:', error));
```

### Python Example
```python
import requests
import json

api_key = 'HOTEL_GROUP6_API_KEY_2024'
api_url = 'https://hotelmanagemt.infinityfreeapp.com/api/bookings.php'

# Minimal booking - just like tour bookings!
booking_data = {
    'hotel_id': 1,
    'room_id': 5,
    'check_in': '2025-01-15',
    'check_out': '2025-01-18',
    'guests': 2
}

# Optional: Add guest details if you want to track them
# booking_data['guest_name'] = 'John Doe'
# booking_data['guest_email'] = 'john@example.com'
# booking_data['service_reference'] = 'TOUR_12345'

headers = {
    'Content-Type': 'application/json',
    'X-API-Key': api_key
}

response = requests.post(api_url, json=booking_data, headers=headers)
result = response.json()

if result['status'] == 'success':
    print(f"Booking ID: {result['data']['id']}")
else:
    print(f"Error: {result['message']}")
```

---

## 🔍 Testing the API

### Using cURL
```bash
# Minimal booking (just 4 required fields!)
curl -X POST https://hotelmanagemt.infinityfreeapp.com/api/bookings.php \
  -H "Content-Type: application/json" \
  -H "X-API-Key: HOTEL_GROUP6_API_KEY_2024" \
  -d '{
    "hotel_id": 1,
    "room_id": 5,
    "check_in": "2025-01-15",
    "check_out": "2025-01-18",
    "guests": 2
  }'

# With optional guest details
curl -X POST https://hotelmanagemt.infinityfreeapp.com/api/bookings.php \
  -H "Content-Type: application/json" \
  -H "X-API-Key: HOTEL_GROUP6_API_KEY_2024" \
  -d '{
    "hotel_id": 1,
    "room_id": 5,
    "check_in": "2025-01-15",
    "check_out": "2025-01-18",
    "guests": 2,
    "guest_name": "John Doe",
    "guest_email": "john@example.com",
    "service_reference": "TOUR_12345"
  }'
```

### Using Postman
1. **Method**: POST
2. **URL**: `https://hotelmanagemt.infinityfreeapp.com/api/bookings.php`
3. **Headers**:
   - `Content-Type`: `application/json`
   - `X-API-Key`: `HOTEL_GROUP6_API_KEY_2024`
4. **Body** (raw JSON):
   ```json
   {
     "hotel_id": 1,
     "room_id": 5,
     "check_in": "2025-01-15",
     "check_out": "2025-01-18",
     "guests": 2,
     "guest_name": "John Doe",
     "guest_email": "john@example.com",
     "service_reference": "TOUR_12345"
   }
   ```

---

## 📊 Response Codes

| Code | Meaning | Description |
|------|---------|-------------|
| 200 | OK | Request successful (GET) |
| 201 | Created | Booking created successfully |
| 400 | Bad Request | Missing or invalid parameters |
| 401 | Unauthorized | Invalid or missing API key |
| 404 | Not Found | Resource not found |
| 409 | Conflict | Room not available for selected dates |
| 500 | Server Error | Internal server error |

---

## ❌ Error Response Examples

### Missing Required Field
```json
{
  "status": "error",
  "message": "Missing required field: hotel_id",
  "code": 400
}
```

### Invalid API Key
```json
{
  "status": "error",
  "message": "Invalid or missing API key",
  "code": 401
}
```

### Room Not Available
```json
{
  "status": "error",
  "message": "Room is not available for the selected dates",
  "code": 409
}
```

### Hotel Not Found
```json
{
  "status": "error",
  "message": "Hotel not found",
  "code": 404
}
```

---

## ℹ️ Get Service Information

Returns metadata about the Hotel API service capabilities.

### Endpoint
```http
GET /hotels.php?action=service_info
```

### Response
```json
{
  "status": "success",
  "data": {
    "service_name": "Hotel Management Service",
    "service_type": "Hotel Booking",
    "version": "1.0.0",
    "capabilities": ["hotel_discovery", "room_booking", "availability_check"],
    "endpoints": [
      "/hotels.php - List/search hotels",
      "/rooms.php - List rooms by hotel",
      "/bookings.php - Create/manage bookings"
    ]
  }
}
```

---

## 🏨 Get Single Hotel Details

Get detailed information about a specific hotel.

### Endpoint
```http
GET /hotels.php?id={hotel_id}
```

### Example
```http
GET /hotels.php?id=1
X-API-Key: HOTEL_GROUP6_API_KEY_2024
```

### Response
```json
{
  "status": "success",
  "data": {
    "id": 1,
    "name": "Grand Palace Hotel",
    "city": "Paris",
    "country": "France",
    "address": "123 Champs-Élysées",
    "description": "Luxury hotel in the heart of Paris...",
    "stars": 5,
    "price": 150.00,
    "min_price": 150.00,
    "amenities": [{"id": 1, "name": "WiFi", "icon": "wifi"}],
    "amenity_names": ["WiFi", "Pool", "Spa"],
    "room_types": [
      {"id": 5, "name": "Deluxe Suite", "base_price": 150.00, "capacity": 2}
    ],
    "image_url": "https://..."
  }
}
```

---

## 🔍 Check Room Availability

Check if specific rooms are available for given dates.

### Endpoint
```http
GET /rooms.php?hotel_id={id}&check_in={date}&check_out={date}
```

### Parameters
| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `hotel_id` | integer | Yes | Hotel ID |
| `check_in` | string | Yes | Start date (YYYY-MM-DD) |
| `check_out` | string | Yes | End date (YYYY-MM-DD) |

### Example
```http
GET /rooms.php?hotel_id=1&check_in=2025-01-15&check_out=2025-01-18
X-API-Key: HOTEL_GROUP6_API_KEY_2024
```

### Response
```json
{
  "status": "success",
  "data": {
    "rooms": [
      {
        "id": 5,
        "room_number": "101",
        "room_type": "Deluxe Suite",
        "base_price": 150.00,
        "capacity": 2,
        "is_available": true
      },
      {
        "id": 6,
        "room_number": "102",
        "room_type": "Standard Room",
        "base_price": 100.00,
        "capacity": 2,
        "is_available": false
      }
    ],
    "available_count": 1,
    "total_count": 2
  }
}
```

---

## 💡 Best Practices

1. **Store Booking ID**: Save the returned `booking_id` in your database for reference
2. **Use service_reference**: Include your tour/taxi/service ID in `service_reference` field to link bookings
3. **Validate Dates**: Ensure check-in is before check-out and both are in the future
4. **Handle Errors**: Always check the `status` field in the response
5. **Secure API Key**: Never expose your API key in client-side code (use server-side)
6. **Guest Details Optional**: Send guest_name/guest_email if you collect them, but they're not required
7. **Check Availability First**: Call `/rooms.php` to verify room availability before booking
8. **Rate Limiting**: Don't make more than 100 requests per minute

---

## 🆘 Support & Contact

**Group 6 - Hotel Management Team**

For API issues or questions:
- Check hotel availability before booking
- Verify room_id exists for the specified hotel_id
- Ensure dates are in YYYY-MM-DD format
- Contact us if you need additional endpoints

---

## 🔄 Changelog

**v1.0.0 - 2025-12-25**
- Initial release
- API key authentication
- Guest booking support
- No user registration required

---

**Happy Integrating! 🎉**
