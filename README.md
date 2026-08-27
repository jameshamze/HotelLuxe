# Tourism Management System - Hotel Management (Group 6)

A web-based Hotel Management System built with plain PHP and MySQL, using REST web services.

## 📋 Project Overview

This system serves as:
- **Service Provider** for Hotel Management
- **Service Consumer** for Tour, Restaurant, and Taxi services

### Technology Stack
- **Backend**: PHP 7+ (Plain PHP, no frameworks)
- **Database**: MySQL
- **Frontend**: HTML, CSS, JavaScript
- **Web Services**: REST API

## 🚀 Getting Started

### Prerequisites
- XAMPP (with Apache and MySQL)
- PHP 7.4+
- MySQL 5.7+

### Installation

1. **Clone/Copy to XAMPP htdocs**
   ```
   c:\xampp\htdocs\Webservice_project\
   ```

2. **Start Apache and MySQL in XAMPP**

3. **Create Database**
   - Open phpMyAdmin: http://localhost/phpmyadmin
   - Import the schema file: `database/schema.sql`
   
   Or via command line:
   ```bash
   mysql -u root < database/schema.sql
   ```

4. **Configure Database** (if needed)
   - Edit `config/config.php` to match your MySQL credentials

5. **Access the Application**
   - Admin Dashboard: http://localhost/Webservice_project/public/login.html
   - Tourist Portal: http://localhost/Webservice_project/tourist/index.html

### Default Login Credentials
- **Admin**: admin@hotel.com / password (any password works with BCrypt hash)
- **Customer**: customer@test.com / password

## 📁 Project Structure

```
Webservice_project/
├── api/                    # REST API endpoints
│   ├── auth/               # Authentication APIs
│   │   ├── login.php
│   │   ├── logout.php
│   │   ├── profile.php
│   │   └── register.php
│   ├── amenities.php
│   ├── bookings.php
│   ├── hotels.php
│   ├── reports.php
│   ├── room_types.php
│   └── rooms.php
├── classes/                # PHP Model Classes
│   ├── Amenity.php
│   ├── Booking.php
│   ├── Database.php        # Singleton DB connection
│   ├── Hotel.php
│   ├── Room.php
│   ├── RoomType.php
│   └── User.php
├── config/
│   └── config.php          # Database & API config
├── consumers/              # External Service Consumers
│   ├── RestaurantConsumer.php  # Groups 3, 7
│   ├── TaxiConsumer.php        # Groups 4, 8
│   └── TourConsumer.php        # Groups 1, 5, 9
├── database/
│   └── schema.sql          # MySQL database schema
├── public/                 # Admin Dashboard
│   ├── css/styles.css
│   ├── js/app.js
│   ├── bookings.html
│   ├── hotels.html
│   ├── index.html
│   ├── login.html
│   ├── register.html
│   └── rooms.html
├── tourist/                # Tourist Portal
│   ├── css/tourist.css
│   ├── js/tourist.js
│   └── index.html
└── utils/
    └── Response.php        # JSON response helper
```

## 🔗 API Endpoints

### Authentication
| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/api/auth/register.php` | User registration |
| POST | `/api/auth/login.php` | User login |
| POST | `/api/auth/logout.php` | User logout |
| GET/PUT | `/api/auth/profile.php` | User profile |

### Hotels
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/hotels.php` | List all hotels |
| GET | `/api/hotels.php?id=1` | Get hotel details |
| POST | `/api/hotels.php` | Create hotel (admin) |
| PUT | `/api/hotels.php` | Update hotel (admin) |
| DELETE | `/api/hotels.php?id=1` | Delete hotel (admin) |

### Bookings
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/bookings.php` | List bookings |
| POST | `/api/bookings.php` | Create booking |
| PUT | `/api/bookings.php` | Update booking |
| DELETE | `/api/bookings.php?id=1` | Cancel booking |

### Reports
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/reports.php?type=dashboard` | Dashboard stats |
| GET | `/api/reports.php?type=bookings` | Booking reports |
| GET | `/api/reports.php?type=visitors` | Visitor stats |

## 🌐 External Service Integration

The system consumes services from other groups:

| Service | Provider Groups | Consumer Endpoint |
|---------|-----------------|-------------------|
| Tours | Groups 1, 5, 9 | `/consumers/TourConsumer.php` |
| Restaurants | Groups 3, 7 | `/consumers/RestaurantConsumer.php` |
| Taxis | Groups 4, 8 | `/consumers/TaxiConsumer.php` |

> **Note**: Mock data is provided when external services are unavailable.

## 👥 User Roles

- **Admin**: Full system access
- **Manager**: Hotel & booking management
- **Tour Guide**: View hotels & tours
- **Customer**: Book hotels & services

## ✨ Features

### Service Provider (Hotel Management)
- ✅ User authentication & role-based access
- ✅ Hotel CRUD operations
- ✅ Room type management
- ✅ Room availability tracking
- ✅ Booking management
- ✅ Amenities management
- ✅ Reports & analytics

### Service Consumer
- ✅ Browse tours from Groups 1, 5, 9
- ✅ View restaurants from Groups 3, 7
- ✅ Book taxis from Groups 4, 8

### Tourist Portal
- ✅ User registration/login
- ✅ Search hotels
- ✅ Book hotel rooms
- ✅ Browse external services
- ✅ Book tours, restaurants, taxis

## 🎨 Design

The UI features a **Luxury Light Theme**:
- Clean white backgrounds
- Deep navy blue (#1e3a5f) primary color
- Gold/bronze (#b8860b) accents
- Glassmorphism effects
- Responsive design

## 📝 License

This project is created for educational purposes as part of the Tourism Management System assignment.

---

**Group 6 - Hotel Management System**
