/**
 * Hotel Management System - Admin Dashboard JavaScript
 * Tourism Management System - Group 6
 */

// API Base URL
const API_BASE = '../api';

// =====================================================
// Authentication Functions
// =====================================================

function getToken() {
    return localStorage.getItem('token');
}

function getUser() {
    const user = localStorage.getItem('user');
    return user ? JSON.parse(user) : null;
}

function getUserRole() {
    const user = getUser();
    return user ? user.role : null;
}

function isAdmin() {
    return getUserRole() === 'admin';
}

function isManager() {
    return getUserRole() === 'manager';
}

function isAdminOrManager() {
    const role = getUserRole();
    return role === 'admin' || role === 'manager';
}

function isCustomer() {
    return getUserRole() === 'customer';
}

function isTourGuide() {
    return getUserRole() === 'tour_guide';
}

function isAuthenticated() {
    return !!getToken();
}

function checkAuth() {
    if (!isAuthenticated()) {
        window.location.href = 'login.html';
        return false;
    }
    return true;
}

// Check if user has access to admin pages
function checkAdminAccess() {
    if (!isAdminOrManager()) {
        showToast('Access denied. Admin or Manager role required.', 'error');
        // Redirect customers/tour guides to a limited view
        if (isCustomer() || isTourGuide()) {
            window.location.href = '../tourist/index.html';
        }
        return false;
    }
    return true;
}

function logout() {
    const token = getToken();
    
    fetch(`${API_BASE}/auth/logout.php`, {
        method: 'POST',
        headers: {
            'Authorization': `Bearer ${token}`
        }
    }).finally(() => {
        localStorage.removeItem('token');
        localStorage.removeItem('user');
        window.location.href = 'login.html';
    });
}

// =====================================================
// API Request Helper
// =====================================================

async function apiRequest(endpoint, method = 'GET', data = null) {
    const token = getToken();
    const headers = {
        'Content-Type': 'application/json'
    };

    if (token) {
        headers['Authorization'] = `Bearer ${token}`;
        headers['X-Auth-Token'] = token;  // Fallback for hosts that strip Authorization
    }

    const options = {
        method,
        headers
    };

    if (data && (method === 'POST' || method === 'PUT')) {
        options.body = JSON.stringify(data);
    }

    try {
        const response = await fetch(`${API_BASE}${endpoint}`, options);
        const result = await response.json();
        
        if (response.status === 401) {
            logout();
            return null;
        }

        return result;
    } catch (error) {
        console.error('API Error:', error);
        showToast('Connection error', 'error');
        return null;
    }
}

// =====================================================
// Toast Notifications
// =====================================================

function showToast(message, type = 'success') {
    const container = document.getElementById('toastContainer');
    if (!container) return;

    const toast = document.createElement('div');
    toast.className = `toast ${type}`;
    
    let icon = 'ri-check-line';
    if (type === 'error') icon = 'ri-error-warning-line';
    if (type === 'warning') icon = 'ri-alert-line';

    toast.innerHTML = `
        <i class="${icon} toast-icon"></i>
        <span class="toast-message">${message}</span>
        <button class="toast-close" onclick="this.parentElement.remove()">
            <i class="ri-close-line"></i>
        </button>
    `;

    container.appendChild(toast);

    setTimeout(() => {
        toast.remove();
    }, 5000);
}

// =====================================================
// Dashboard Functions
// =====================================================

async function loadDashboardStats() {
    const result = await apiRequest('/reports.php?type=dashboard');
    
    if (result && result.success) {
        const stats = result.data;
        
        // Update stat cards
        document.getElementById('totalHotels').textContent = stats.hotels?.total || 0;
        document.getElementById('totalRooms').textContent = stats.rooms?.total || 0;
        document.getElementById('totalBookings').textContent = stats.bookings?.total || 0;
        document.getElementById('totalRevenue').textContent = formatCurrency(stats.bookings?.revenue || 0);
    }
}

async function loadRecentBookings() {
    const result = await apiRequest('/bookings.php?limit=5');
    
    if (result && result.success) {
        const tbody = document.getElementById('recentBookingsTable');
        if (!tbody) return;

        tbody.innerHTML = result.data.bookings.map(booking => {
            // Determine guest name to display
            let guestName = '';
            if (booking.first_name && booking.last_name) {
                guestName = `${booking.first_name} ${booking.last_name}`;
            } else if (booking.guest_name) {
                guestName = booking.guest_name;
            } else if (booking.service_reference) {
                guestName = `API: ${booking.service_reference}`;
            } else {
                guestName = 'External Booking';
            }
            
            return `
            <tr>
                <td>${booking.hotel_name}</td>
                <td>${guestName}</td>
                <td>${formatDate(booking.check_in)}</td>
                <td>${formatDate(booking.check_out)}</td>
                <td><span class="badge badge-${getStatusClass(booking.status)}">${booking.status}</span></td>
                <td>${formatCurrency(booking.total_price)}</td>
            </tr>
        `}).join('');
    }
}

// =====================================================
// Hotels Functions
// =====================================================

async function loadHotels() {
    const result = await apiRequest('/hotels.php');
    const canEdit = isAdminOrManager();
    
    if (result && result.success) {
        const container = document.getElementById('hotelsGrid');
        if (!container) return;

        if (result.data.hotels.length === 0) {
            container.innerHTML = `
                <div class="empty-state" style="grid-column: 1/-1;">
                    <i class="ri-hotel-line empty-state-icon"></i>
                    <h3>No Hotels Found</h3>
                    <p>Add your first hotel to get started.</p>
                </div>
            `;
            return;
        }

        container.innerHTML = result.data.hotels.map(hotel => `
            <div class="hotel-card">
                <div class="hotel-card-image">
                    <img src="${hotel.image_url || 'https://via.placeholder.com/400x200?text=Hotel'}" alt="${hotel.name}">
                    <span class="hotel-card-badge">${hotel.star_rating} ★</span>
                </div>
                <div class="hotel-card-content">
                    <h3 class="hotel-card-title">${hotel.name}</h3>
                    <p class="hotel-card-location">
                        <i class="ri-map-pin-line"></i>
                        ${hotel.city}, ${hotel.country}
                    </p>
                    <div class="hotel-card-amenities">
                        ${hotel.amenities?.slice(0, 4).map(a => `
                            <span class="amenity-tag">
                                <i class="ri-${getAmenityIcon(a.name)}-line"></i>
                                ${a.name}
                            </span>
                        `).join('') || ''}
                    </div>
                    <div class="hotel-card-footer">
                        <span>
                            <strong>${hotel.available_rooms}</strong> rooms available
                        </span>
                        ${canEdit ? `
                        <div>
                            <button class="btn btn-sm btn-outline" onclick="editHotel(${hotel.id})">
                                <i class="ri-edit-line"></i>
                            </button>
                            <button class="btn btn-sm btn-danger" onclick="deleteHotel(${hotel.id})">
                                <i class="ri-delete-bin-line"></i>
                            </button>
                        </div>
                        ` : `
                        <button class="btn btn-sm btn-primary" onclick="viewHotelDetails(${hotel.id})">
                            <i class="ri-eye-line"></i> View
                        </button>
                        `}
                    </div>
                </div>
            </div>
        `).join('');
    }
}

async function addHotel(formData) {
    const result = await apiRequest('/hotels.php', 'POST', formData);
    
    if (result && result.success) {
        showToast('Hotel created successfully!', 'success');
        closeModal('hotelModal');
        loadHotels();
    } else {
        showToast(result?.message || 'Failed to create hotel', 'error');
    }
}

async function editHotel(id) {
    const result = await apiRequest(`/hotels.php?id=${id}`);
    
    if (result && result.success) {
        const hotel = result.data;
        
        document.getElementById('hotelId').value = hotel.id;
        document.getElementById('hotelName').value = hotel.name;
        document.getElementById('hotelDescription').value = hotel.description || '';
        document.getElementById('hotelAddress').value = hotel.address || '';
        document.getElementById('hotelCity').value = hotel.city || '';
        document.getElementById('hotelCountry').value = hotel.country || '';
        document.getElementById('hotelStarRating').value = hotel.star_rating || 3;
        document.getElementById('hotelImageUrl').value = hotel.image_url || '';
        document.getElementById('hotelEmail').value = hotel.contact_email || '';
        document.getElementById('hotelPhone').value = hotel.contact_phone || '';
        document.getElementById('hotelStatus').value = hotel.status || 'active';
        
        document.getElementById('hotelModalTitle').textContent = 'Edit Hotel';
        openModal('hotelModal');
    }
}

async function updateHotel(id, formData) {
    formData.id = id;
    const result = await apiRequest('/hotels.php', 'PUT', formData);
    
    if (result && result.success) {
        showToast('Hotel updated successfully!', 'success');
        closeModal('hotelModal');
        loadHotels();
    } else {
        showToast(result?.message || 'Failed to update hotel', 'error');
    }
}

async function deleteHotel(id) {
    if (!confirm('Are you sure you want to delete this hotel?')) return;
    
    const result = await apiRequest(`/hotels.php?id=${id}`, 'DELETE');
    
    if (result && result.success) {
        showToast('Hotel deleted successfully!', 'success');
        loadHotels();
    } else {
        showToast(result?.message || 'Failed to delete hotel', 'error');
    }
}

// =====================================================
// Rooms Functions
// =====================================================

async function loadRooms() {
    const hotelId = document.getElementById('filterHotel')?.value;
    const status = document.getElementById('filterStatus')?.value;
    
    let endpoint = '/rooms.php';
    const params = [];
    if (hotelId) params.push(`hotel_id=${hotelId}`);
    if (status) params.push(`status=${status}`);
    if (params.length) endpoint += '?' + params.join('&');

    const result = await apiRequest(endpoint);
    
    if (result && result.success) {
        const tbody = document.getElementById('roomsTable');
        if (!tbody) return;

        if (result.data.rooms.length === 0) {
            tbody.innerHTML = `
                <tr>
                    <td colspan="7" class="empty-state">
                        <i class="ri-door-line empty-state-icon"></i>
                        <h3>No Rooms Found</h3>
                        <p>Add rooms to your hotels.</p>
                    </td>
                </tr>
            `;
            return;
        }

        tbody.innerHTML = result.data.rooms.map(room => `
            <tr>
                <td>${room.hotel_name}</td>
                <td>${room.room_number}</td>
                <td>${room.room_type_name}</td>
                <td>Floor ${room.floor}</td>
                <td>${formatCurrency(room.base_price)}/night</td>
                <td><span class="badge badge-${getRoomStatusClass(room.status)}">${room.status}</span></td>
                <td>
                    <button class="btn btn-sm btn-outline" onclick="editRoom(${room.id})">
                        <i class="ri-edit-line"></i>
                    </button>
                    <button class="btn btn-sm btn-danger" onclick="deleteRoom(${room.id})">
                        <i class="ri-delete-bin-line"></i>
                    </button>
                </td>
            </tr>
        `).join('');
    }
}

async function loadRoomTypes(hotelId = null) {
    let endpoint = '/room_types.php';
    if (hotelId) endpoint += `?hotel_id=${hotelId}`;
    
    const result = await apiRequest(endpoint);
    
    if (result && result.success) {
        return result.data.room_types;
    }
    return [];
}

async function editRoom(id) {
    const result = await apiRequest(`/rooms.php?id=${id}`);
    
    if (result && result.success) {
        const room = result.data;
        
        // Populate the form
        document.getElementById('roomId').value = room.id;
        document.getElementById('roomHotelId').value = room.hotel_id;
        document.getElementById('roomNumber').value = room.room_number;
        document.getElementById('roomFloor').value = room.floor || 1;
        document.getElementById('roomStatus').value = room.status || 'available';
        
        // Load room types for selected hotel and set the value
        const roomTypes = await loadRoomTypes(room.hotel_id);
        const roomTypeSelect = document.getElementById('roomTypeId');
        if (roomTypeSelect) {
            roomTypeSelect.innerHTML = roomTypes.map(rt => `
                <option value="${rt.id}" ${rt.id == room.room_type_id ? 'selected' : ''}>${rt.name} - $${rt.base_price}/night</option>
            `).join('');
        }
        
        document.getElementById('roomModalTitle').textContent = 'Edit Room';
        openModal('roomModal');
    } else {
        showToast(result?.message || 'Failed to load room', 'error');
    }
}

async function addRoom(formData) {
    const result = await apiRequest('/rooms.php', 'POST', formData);
    
    if (result && result.success) {
        showToast('Room created successfully!', 'success');
        closeModal('roomModal');
        loadRooms();
    } else {
        showToast(result?.message || 'Failed to create room', 'error');
    }
}

async function updateRoom(id, formData) {
    formData.id = id;
    const result = await apiRequest('/rooms.php', 'PUT', formData);
    
    if (result && result.success) {
        showToast('Room updated successfully!', 'success');
        closeModal('roomModal');
        loadRooms();
    } else {
        showToast(result?.message || 'Failed to update room', 'error');
    }
}

async function deleteRoom(id) {
    if (!confirm('Are you sure you want to delete this room?')) return;
    
    const result = await apiRequest(`/rooms.php?id=${id}`, 'DELETE');
    
    if (result && result.success) {
        showToast('Room deleted successfully!', 'success');
        loadRooms();
    } else {
        showToast(result?.message || 'Failed to delete room', 'error');
    }
}

function openAddRoomModal() {
    // Reset form
    document.getElementById('roomId').value = '';
    document.getElementById('roomNumber').value = '';
    document.getElementById('roomFloor').value = '1';
    document.getElementById('roomStatus').value = 'available';
    
    document.getElementById('roomModalTitle').textContent = 'Add New Room';
    openModal('roomModal');
}

async function handleRoomFormSubmit(event) {
    event.preventDefault();
    
    const roomId = document.getElementById('roomId').value;
    const formData = {
        hotel_id: document.getElementById('roomHotelId').value,
        room_type_id: document.getElementById('roomTypeId').value,
        room_number: document.getElementById('roomNumber').value,
        floor: document.getElementById('roomFloor').value,
        status: document.getElementById('roomStatus').value
    };
    
    if (roomId) {
        await updateRoom(roomId, formData);
    } else {
        await addRoom(formData);
    }
}

// =====================================================
// Bookings Functions
// =====================================================

async function loadBookings() {
    const status = document.getElementById('filterBookingStatus')?.value;
    
    let endpoint = '/bookings.php';
    if (status) endpoint += `?status=${status}`;

    const result = await apiRequest(endpoint);
    
    if (result && result.success) {
        const tbody = document.getElementById('bookingsTable');
        if (!tbody) return;

        if (result.data.bookings.length === 0) {
            tbody.innerHTML = `
                <tr>
                    <td colspan="8" class="empty-state">
                        <i class="ri-calendar-line empty-state-icon"></i>
                        <h3>No Bookings Found</h3>
                    </td>
                </tr>
            `;
            return;
        }

        tbody.innerHTML = result.data.bookings.map(booking => {
            // Determine guest name to display
            let guestName = '';
            if (booking.first_name && booking.last_name) {
                // User booking - show user name
                guestName = `${booking.first_name} ${booking.last_name}`;
            } else if (booking.guest_name) {
                // API booking with guest name
                guestName = `${booking.guest_name} <span class="badge badge-info" style="font-size: 0.7em;">Guest</span>`;
            } else if (booking.service_reference) {
                // API booking with service reference
                guestName = `API: ${booking.service_reference} <span class="badge badge-info" style="font-size: 0.7em;">External</span>`;
            } else {
                // API booking without details
                guestName = `<span style="color: var(--accent);">External Booking</span> <span class="badge badge-info" style="font-size: 0.7em;">API</span>`;
            }
            
            return `
            <tr>
                <td>#${booking.id}</td>
                <td>${guestName}</td>
                <td>${booking.hotel_name}</td>
                <td>Room ${booking.room_number}</td>
                <td>${formatDate(booking.check_in)}</td>
                <td>${formatDate(booking.check_out)}</td>
                <td><span class="badge badge-${getStatusClass(booking.status)}">${booking.status}</span></td>
                <td>${formatCurrency(booking.total_price)}</td>
                <td>
                    <button class="btn btn-sm btn-success" onclick="updateBookingStatus(${booking.id}, 'confirmed')" title="Confirm">
                        <i class="ri-check-line"></i>
                    </button>
                    <button class="btn btn-sm btn-danger" onclick="updateBookingStatus(${booking.id}, 'cancelled')" title="Cancel">
                        <i class="ri-close-line"></i>
                    </button>
                </td>
            </tr>
        `}).join('');
    }
}

async function updateBookingStatus(id, status) {
    const result = await apiRequest('/bookings.php', 'PUT', { id, status });
    
    if (result && result.success) {
        showToast(`Booking ${status}!`, 'success');
        loadBookings();
    } else {
        showToast(result?.message || 'Failed to update booking', 'error');
    }
}

// =====================================================
// Modal Functions
// =====================================================

function openModal(modalId) {
    const modal = document.getElementById(modalId);
    if (modal) {
        modal.classList.add('active');
    }
}

function closeModal(modalId) {
    const modal = document.getElementById(modalId);
    if (modal) {
        modal.classList.remove('active');
        // Reset form
        const form = modal.querySelector('form');
        if (form) form.reset();
    }
}

// Close modal when clicking outside
document.addEventListener('click', function(e) {
    if (e.target.classList.contains('modal-overlay')) {
        e.target.classList.remove('active');
    }
});

// =====================================================
// Utility Functions
// =====================================================

function formatCurrency(amount) {
    return new Intl.NumberFormat('en-US', {
        style: 'currency',
        currency: 'USD'
    }).format(amount);
}

function formatDate(dateStr) {
    return new Date(dateStr).toLocaleDateString('en-US', {
        year: 'numeric',
        month: 'short',
        day: 'numeric'
    });
}

function getStatusClass(status) {
    switch (status) {
        case 'confirmed': return 'success';
        case 'completed': return 'success';
        case 'pending': return 'warning';
        case 'cancelled': return 'danger';
        default: return 'info';
    }
}

function getRoomStatusClass(status) {
    switch (status) {
        case 'available': return 'success';
        case 'occupied': return 'warning';
        case 'maintenance': return 'danger';
        default: return 'info';
    }
}

function getAmenityIcon(name) {
    const icons = {
        'WiFi': 'wifi',
        'Pool': 'water',
        'Spa': 'heart-pulse',
        'Gym': 'run',
        'Restaurant': 'restaurant',
        'Room Service': 'service',
        'Parking': 'parking',
        'Bar': 'goblet',
        'Conference Room': 'presentation',
        'Airport Shuttle': 'plane'
    };
    return icons[name] || 'star';
}

// =====================================================
// UI Initialization
// =====================================================

function updateUserInfo() {
    const user = getUser();
    if (user) {
        const nameEl = document.querySelector('.user-info .name');
        const roleEl = document.querySelector('.user-info .role');
        const avatarEl = document.querySelector('.user-avatar');
        
        if (nameEl) nameEl.textContent = `${user.first_name} ${user.last_name}`;
        if (roleEl) roleEl.textContent = user.role.charAt(0).toUpperCase() + user.role.slice(1);
        if (avatarEl) avatarEl.textContent = (user.first_name?.[0] || '') + (user.last_name?.[0] || '');
    }
}

function initSidebar() {
    const currentPage = window.location.pathname.split('/').pop();
    const navLinks = document.querySelectorAll('.nav-link');
    
    navLinks.forEach(link => {
        const href = link.getAttribute('href');
        if (href === currentPage) {
            link.classList.add('active');
        }
    });
}

// Apply role-based UI restrictions
function applyRoleBasedUI() {
    const user = getUser();
    const role = user?.role;
    
    // Elements with data-role attribute will be shown/hidden based on role
    document.querySelectorAll('[data-roles]').forEach(el => {
        const allowedRoles = el.dataset.roles.split(',');
        if (!allowedRoles.includes(role)) {
            el.style.display = 'none';
        }
    });
    
    // Elements with data-hide-roles will be hidden for specific roles
    document.querySelectorAll('[data-hide-roles]').forEach(el => {
        const hiddenRoles = el.dataset.hideRoles.split(',');
        if (hiddenRoles.includes(role)) {
            el.style.display = 'none';
        }
    });

    // Update header based on role
    const headerTitle = document.querySelector('.header-left h1');
    const headerDesc = document.querySelector('.header-left p');
    
    if (headerTitle && headerDesc) {
        switch(role) {
            case 'admin':
                headerDesc.textContent = 'Full system access - Manage all hotels, rooms, and bookings';
                break;
            case 'manager':
                headerDesc.textContent = 'Hotel Manager - Manage hotels and bookings';
                break;
            case 'customer':
                headerDesc.textContent = 'View your bookings and browse hotels';
                break;
            case 'tour_guide':
                headerDesc.textContent = 'Tour Guide Portal - View hotels and tours';
                break;
        }
    }

    // Show role badge
    const roleEl = document.querySelector('.user-info .role');
    if (roleEl) {
        roleEl.classList.add(`role-${role}`);
    }

    // Restrict edit/delete buttons for non-admin users
    if (!isAdminOrManager()) {
        document.querySelectorAll('.btn-danger, [onclick*="delete"], [onclick*="Delete"]').forEach(btn => {
            btn.style.display = 'none';
        });
        document.querySelectorAll('[onclick*="edit"], [onclick*="Edit"]').forEach(btn => {
            btn.style.display = 'none';
        });
    }

    // Customer-specific: Only show their own bookings link
    if (isCustomer()) {
        // Hide admin-only nav items
        document.querySelectorAll('.nav-item').forEach(item => {
            const link = item.querySelector('.nav-link');
            if (link) {
                const href = link.getAttribute('href');
                // Customers can only access bookings (their own) and dashboard
                if (href === 'hotels.html' || href === 'rooms.html' || href === 'reports.html') {
                    item.style.display = 'none';
                }
            }
        });
        // Update stat cards - hide revenue for customers
        const revenueCard = document.querySelector('.stat-icon.revenue')?.closest('.stat-card');
        if (revenueCard) revenueCard.style.display = 'none';
    }

    // Tour Guide: Limited access
    if (isTourGuide()) {
        document.querySelectorAll('.nav-item').forEach(item => {
            const link = item.querySelector('.nav-link');
            if (link) {
                const href = link.getAttribute('href');
                // Tour guides can view hotels and bookings but not rooms/reports
                if (href === 'rooms.html' || href === 'reports.html') {
                    item.style.display = 'none';
                }
            }
        });
    }
}

// =====================================================
// Initialize on Page Load
// =====================================================

document.addEventListener('DOMContentLoaded', function() {
    // Check if on auth pages
    const isAuthPage = ['login.html', 'register.html'].includes(window.location.pathname.split('/').pop());
    
    if (!isAuthPage) {
        if (!checkAuth()) return;
        updateUserInfo();
        initSidebar();
        applyRoleBasedUI();
        
        // Show welcome message with role
        const user = getUser();
        if (user) {
            const roleNames = {
                'admin': 'Administrator',
                'manager': 'Hotel Manager',
                'customer': 'Customer',
                'tour_guide': 'Tour Guide'
            };
            console.log(`Welcome ${user.first_name}! You are logged in as: ${roleNames[user.role] || user.role}`);
        }
    }
});
