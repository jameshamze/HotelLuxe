# HotelLuxe - Hotel & Hospitality Management System

A modern, full-featured web-based Hotel and Hospitality Management System built with PHP, MySQL, and RESTful web services.

---

## 🌟 Overview

**HotelLuxe** is a comprehensive platform designed for hotels and tourism operators to manage properties, rooms, reservations, and guest experiences seamlessly. Built with a service-oriented architecture, it functions as both a core accommodation provider and an integration hub for external travel services.

### Key Highlights
- **Property & Room Management**: Full catalog management with room categories, pricing, capacity, and live availability tracking.
- **Reservation Workflow**: Streamlined booking pipeline for guests and operators with instant status updates.
- **Role-Based Access Control**: Tailored dashboards for Administrators, Managers, Guides, and Guests.
- **Service Integration**: Extensible REST consumers to connect third-party tours, dining, and transportation services.
- **Analytics & Reporting**: Real-time performance dashboards tracking occupancy, revenue, and visitor metrics.
- **Modern Responsive UI**: Premium luxury theme crafted with responsive layouts and glassmorphism styling.

---

## 🛠️ Technology Stack

- **Backend**: PHP 7.4+ / PHP 8.x
- **Database**: MySQL 5.7+ / MariaDB 10.4+
- **Frontend**: HTML5, CSS3 (Vanilla CSS with Custom Design System), Modern JavaScript (ES6+)
- **Architecture**: RESTful API / MVC Design Pattern

---

## 🚀 Quick Start

### Prerequisites
- PHP 7.4 or higher
- MySQL 5.7+ / MariaDB
- Web server (Apache, Nginx, or PHP Built-in Server)

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/jameshamze/HotelLuxe.git
   cd HotelLuxe
   ```

2. **Environment Configuration**
   - Copy `.env.production` (or create `.env`) in the root directory:
   ```ini
   DB_HOST=localhost
   DB_NAME=tourism_hotel_management
   DB_USER=root
   DB_PASS=
   APP_ENV=development
   ```

3. **Database Setup**
   - Import the schema into your MySQL database:
   ```bash
   mysql -u root -p tourism_hotel_management < database/schema.sql
   ```

4. **Run the Application**
   - Using PHP built-in server:
   ```bash
   php -S localhost:8000
   ```
   - Or deploy to your web server (e.g. Apache `htdocs` / `www` directory).

5. **Access the Application**
   - **Guest Portal**: `http://localhost:8000/tourist/` (or `http://localhost:8000/`)
   - **Portal Login**: `http://localhost:8000/public/login.html`
   - **Admin / Operator Dashboard**: `http://localhost:8000/public/index.html`

---

## 📁 Architecture & Directory Layout

```
HotelLuxe/
├── api/                    # RESTful API endpoints
│   ├── auth/               # Authentication & session endpoints
│   ├── amenities.php       # Amenities management API
│   ├── bookings.php        # Reservation lifecycle API
│   ├── hotels.php          # Hotel properties catalog API
│   ├── reports.php         # Analytics & statistics API
│   ├── room_types.php      # Category & tier API
│   └── rooms.php           # Room inventory API
├── classes/                # Data models & business logic
├── config/                 # Environment & database connection configuration
├── consumers/              # External service integration clients
├── database/               # Database schema definitions & migrations
├── public/                 # Management dashboards & administrative portal
├── tourist/                # Guest-facing portal & booking interface
└── utils/                  # Shared helper utilities & JSON response handlers
```

---

## 🔌 API Reference Overview

| Resource | Method | Endpoint | Description |
| :--- | :--- | :--- | :--- |
| **Auth** | `POST` | `/api/auth/login.php` | User authentication |
| **Auth** | `POST` | `/api/auth/register.php` | Account registration |
| **Hotels** | `GET` | `/api/hotels.php` | List available properties |
| **Hotels** | `POST` | `/api/hotels.php` | Create new property record |
| **Rooms** | `GET` | `/api/rooms.php` | Retrieve room inventory |
| **Bookings** | `GET` | `/api/bookings.php` | Retrieve reservations |
| **Bookings** | `POST` | `/api/bookings.php` | Create a new reservation |
| **Reports** | `GET` | `/api/reports.php` | Operational metrics & analytics |

---

## 📄 License

This project is open-source software licensed under the MIT License.
