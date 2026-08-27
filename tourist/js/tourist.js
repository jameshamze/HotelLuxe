/**
 * Tourist Portal JavaScript
 * Tourism Management System - Hotel Management (Group 6)
 */

const API_BASE = '../api';
const CONSUMERS_BASE = '../consumers';

// =====================================================
// Authentication
// =====================================================

function getToken() {
    // Check both tourist portal token and main dashboard token for compatibility
    return localStorage.getItem('tourist_token') || localStorage.getItem('token');
}

function getUser() {
    // Check both tourist portal user and main dashboard user for compatibility
    const user = localStorage.getItem('tourist_user') || localStorage.getItem('user');
    return user ? JSON.parse(user) : null;
}

function isLoggedIn() {
    return !!getToken();
}

function updateAuthUI() {
    const authSection = document.getElementById('authSection');
    const user = getUser();
    
    if (user) {
        authSection.innerHTML = `
            <div class="nav-user">
                <div class="nav-avatar">${(user.first_name?.[0] || '') + (user.last_name?.[0] || '')}</div>
                <span>${user.first_name} ${user.last_name}</span>
            </div>
            <button class="btn btn-outline" onclick="logout()">Logout</button>
        `;
    } else {
        authSection.innerHTML = `
            <button class="btn btn-outline" onclick="openModal('loginModal')">Sign In</button>
            <button class="btn btn-accent" onclick="openModal('registerModal')">Register</button>
        `;
    }
}

async function login(email, password) {
    try {
        const response = await fetch(`${API_BASE}/auth/login.php`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ email, password })
        });
        
        const data = await response.json();
        
        if (data.success) {
            localStorage.setItem('tourist_token', data.data.token);
            localStorage.setItem('tourist_user', JSON.stringify(data.data.user));
            showToast('Welcome back!', 'success');
            closeModal('loginModal');
            updateAuthUI();
        } else {
            showToast(data.message || 'Login failed', 'error');
        }
    } catch (error) {
        showToast('Connection error', 'error');
    }
}

async function register(formData) {
    try {
        const response = await fetch(`${API_BASE}/auth/register.php`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(formData)
        });
        
        const data = await response.json();
        
        if (data.success) {
            showToast('Registration successful! Please login.', 'success');
            closeModal('registerModal');
            openModal('loginModal');
        } else {
            showToast(data.message || 'Registration failed', 'error');
        }
    } catch (error) {
        showToast('Connection error', 'error');
    }
}

function logout() {
    // Clear both tourist portal tokens and main dashboard tokens
    localStorage.removeItem('tourist_token');
    localStorage.removeItem('tourist_user');
    localStorage.removeItem('token');
    localStorage.removeItem('user');
    showToast('Logged out successfully', 'success');
    updateAuthUI();
}

// =====================================================
// Hotels
// =====================================================

// Pagination state
let allHotels = [];
let currentPage = 1;
const HOTELS_PER_PAGE = 9;

async function loadHotels(search = '') {
    const container = document.getElementById('hotelsContainer');
    container.innerHTML = '<div class="loading"><div class="spinner"></div></div>';
    
    try {
        let url = `${API_BASE}/hotels.php`;
        if (search) url += `?search=${encodeURIComponent(search)}`;
        
        const response = await fetch(url);
        const data = await response.json();
        
        if (data.success && data.data.hotels.length > 0) {
            allHotels = data.data.hotels;
            currentPage = 1;
            renderHotelsPage();
        } else {
            container.innerHTML = '<p style="text-align: center; padding: 2rem; color: var(--gray);">No hotels found.</p>';
            renderPagination(0, 0);
        }
    } catch (error) {
        container.innerHTML = '<p style="text-align: center; padding: 2rem; color: var(--danger);">Error loading hotels.</p>';
    }
}

function renderHotelsPage() {
    const container = document.getElementById('hotelsContainer');
    const totalPages = Math.ceil(allHotels.length / HOTELS_PER_PAGE);
    const startIndex = (currentPage - 1) * HOTELS_PER_PAGE;
    const endIndex = startIndex + HOTELS_PER_PAGE;
    const hotelsToShow = allHotels.slice(startIndex, endIndex);
    
    container.innerHTML = hotelsToShow.map(hotel => `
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
                    ${hotel.amenities?.slice(0, 3).map(a => `
                        <span class="amenity-tag">
                            <i class="ri-${getAmenityIcon(a.name)}-line"></i>
                            ${a.name}
                        </span>
                    `).join('') || ''}
                </div>
                <p class="hotel-card-description">${hotel.description?.substring(0, 100) || 'Luxury accommodation with world-class amenities'}...</p>
                <div class="hotel-card-footer">
                    <div>
                        <span class="hotel-price">From $${hotel.min_price || hotel.room_types?.[0]?.base_price || '---'}</span>
                        <span>/night</span>
                    </div>
                    <div class="card-actions">
                        <button class="btn btn-outline btn-sm" onclick="showDetails('hotel', '${hotel.name.replace(/'/g, "\\'")}', '${hotel.city}, ${hotel.country}', '${(hotel.description || 'Luxury accommodation with world-class amenities and exceptional service.').replace(/'/g, "\\'")}', '${hotel.image_url || ''}', 'From $${hotel.min_price || hotel.room_types?.[0]?.base_price || '---'}/night')">
                            <i class="ri-compass-3-line"></i> Explore
                        </button>
                        <button class="btn btn-accent btn-sm" onclick="openBookingModal(${hotel.id})">Book</button>
                    </div>
                </div>
            </div>
        </div>
    `).join('');
    
    renderPagination(currentPage, totalPages);
}

function renderPagination(current, total) {
    let paginationContainer = document.getElementById('hotelsPagination');
    
    // Create container if it doesn't exist
    if (!paginationContainer) {
        const hotelsSection = document.getElementById('hotelsContainer').parentElement;
        paginationContainer = document.createElement('div');
        paginationContainer.id = 'hotelsPagination';
        paginationContainer.className = 'pagination-container';
        hotelsSection.appendChild(paginationContainer);
    }
    
    if (total <= 1) {
        paginationContainer.innerHTML = '';
        return;
    }
    
    // Generate page numbers
    let pageNumbers = '';
    const maxVisible = 5;
    let startPage = Math.max(1, current - Math.floor(maxVisible / 2));
    let endPage = Math.min(total, startPage + maxVisible - 1);
    
    if (endPage - startPage + 1 < maxVisible) {
        startPage = Math.max(1, endPage - maxVisible + 1);
    }
    
    if (startPage > 1) {
        pageNumbers += `<button class="pagination-btn" onclick="goToPage(1)">1</button>`;
        if (startPage > 2) pageNumbers += `<span class="pagination-dots">...</span>`;
    }
    
    for (let i = startPage; i <= endPage; i++) {
        pageNumbers += `<button class="pagination-btn ${i === current ? 'active' : ''}" onclick="goToPage(${i})">${i}</button>`;
    }
    
    if (endPage < total) {
        if (endPage < total - 1) pageNumbers += `<span class="pagination-dots">...</span>`;
        pageNumbers += `<button class="pagination-btn" onclick="goToPage(${total})">${total}</button>`;
    }
    
    paginationContainer.innerHTML = `
        <div class="pagination">
            <button class="pagination-btn pagination-prev" onclick="prevPage()" ${current === 1 ? 'disabled' : ''}>
                <i class="ri-arrow-left-s-line"></i> Previous
            </button>
            <div class="pagination-numbers">
                ${pageNumbers}
            </div>
            <button class="pagination-btn pagination-next" onclick="nextPage()" ${current === total ? 'disabled' : ''}>
                Next <i class="ri-arrow-right-s-line"></i>
            </button>
        </div>
        <p class="pagination-info">Showing ${(current - 1) * HOTELS_PER_PAGE + 1}-${Math.min(current * HOTELS_PER_PAGE, allHotels.length)} of ${allHotels.length} hotels</p>
    `;
}

function goToPage(page) {
    currentPage = page;
    renderHotelsPage();
    // Scroll to hotels section
    document.getElementById('hotelsContainer').scrollIntoView({ behavior: 'smooth', block: 'start' });
}

function prevPage() {
    if (currentPage > 1) {
        currentPage--;
        renderHotelsPage();
        document.getElementById('hotelsContainer').scrollIntoView({ behavior: 'smooth', block: 'start' });
    }
}

function nextPage() {
    const totalPages = Math.ceil(allHotels.length / HOTELS_PER_PAGE);
    if (currentPage < totalPages) {
        currentPage++;
        renderHotelsPage();
        document.getElementById('hotelsContainer').scrollIntoView({ behavior: 'smooth', block: 'start' });
    }
}

async function openBookingModal(hotelId) {
    if (!isLoggedIn()) {
        showToast('Please login to book a hotel', 'warning');
        openModal('loginModal');
        return;
    }
    
    try {
        const response = await fetch(`${API_BASE}/hotels.php?id=${hotelId}`);
        const data = await response.json();
        
        if (data.success) {
            const hotel = data.data;
            document.getElementById('bookingHotelId').value = hotel.id;
            document.getElementById('bookingHotelName').textContent = hotel.name;
            
            // Populate room types
            const roomSelect = document.getElementById('bookingRoomType');
            roomSelect.innerHTML = hotel.room_types?.map(rt => `
                <option value="${rt.id}" data-price="${rt.base_price}">
                    ${rt.name} - $${rt.base_price}/night (${rt.available_count || 0} available)
                </option>
            `).join('') || '<option value="">No rooms available</option>';
            
            openModal('bookingModal');
        }
    } catch (error) {
        showToast('Error loading hotel details', 'error');
    }
}

async function submitBooking() {
    const hotelId = document.getElementById('bookingHotelId').value;
    const roomTypeId = document.getElementById('bookingRoomType').value;
    const checkIn = document.getElementById('bookingCheckIn').value;
    const checkOut = document.getElementById('bookingCheckOut').value;
    const guests = document.getElementById('bookingGuests').value;
    
    if (!roomTypeId || !checkIn || !checkOut) {
        showToast('Please fill in all fields', 'error');
        return;
    }
    
    try {
        // First get available room for this type
        const roomResponse = await fetch(`${API_BASE}/rooms.php?hotel_id=${hotelId}&check_in=${checkIn}&check_out=${checkOut}`);
        const roomData = await roomResponse.json();
        
        if (!roomData.success || !roomData.data.rooms.length) {
            showToast('No rooms available for selected dates', 'error');
            return;
        }
        
        const room = roomData.data.rooms.find(r => r.room_type_id == roomTypeId);
        if (!room) {
            showToast('Selected room type not available', 'error');
            return;
        }
        
        // Create booking
        const response = await fetch(`${API_BASE}/bookings.php`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
                'Authorization': `Bearer ${getToken()}`,
                'X-Auth-Token': getToken()  // Fallback for hosts that strip Authorization
            },
            body: JSON.stringify({
                hotel_id: hotelId,
                room_id: room.id,
                check_in: checkIn,
                check_out: checkOut,
                guests: parseInt(guests)
            })
        });
        
        const data = await response.json();
        
        if (data.success) {
            showToast('Booking confirmed! Check your bookings.', 'success');
            closeModal('bookingModal');
        } else {
            showToast(data.message || 'Booking failed', 'error');
        }
    } catch (error) {
        showToast('Error creating booking', 'error');
    }
}

// =====================================================
// External Services
// =====================================================

async function loadTours() {
    const container = document.getElementById('toursContainer');
    container.innerHTML = '<div class="loading"><div class="spinner"></div></div>';
    
    try {
        const response = await fetch(`${CONSUMERS_BASE}/TourConsumer.php`);
        const data = await response.json();
        
        if (data.success && data.data.tours.length > 0) {
            container.innerHTML = data.data.tours.map(tour => `
                <div class="hotel-card">
                    <div class="hotel-card-image">
                        <img src="${tour.image_url}" alt="${tour.name}">
                        <span class="hotel-card-badge"><i class="ri-compass-line"></i> Tour</span>
                    </div>
                    <div class="hotel-card-content">
                        <h3 class="hotel-card-title">${tour.name}</h3>
                        <p class="hotel-card-location">
                            <i class="ri-map-pin-line"></i>
                            ${tour.destination}
                        </p>
                        <div class="hotel-card-amenities">
                            <span class="amenity-tag">
                                <i class="ri-time-line"></i>
                                ${tour.duration}
                            </span>
                            <span class="amenity-tag">
                                <i class="ri-group-line"></i>
                                Group Tour
                            </span>
                        </div>
                        <p class="hotel-card-description">${tour.description?.substring(0, 100) || ''}...</p>
                        <div class="hotel-card-footer">
                            <div>
                                <span class="hotel-price">$${tour.price}</span>
                                <span>/person</span>
                            </div>
                            <div class="card-actions">
                                <button class="btn btn-outline btn-sm" onclick="showDetails('tour', '${tour.name.replace(/'/g, "\\'")}', '${tour.destination}', '${(tour.description || '').replace(/'/g, "\\'")}', '${tour.image_url}', '$${tour.price}/person')">
                                    <i class="ri-compass-3-line"></i> Explore
                                </button>
                                <button class="btn btn-accent btn-sm" onclick="bookTour(${tour.id}, '${tour.name.replace(/'/g, "\\'")}')">Book</button>
                            </div>
                        </div>
                    </div>
                </div>
            `).join('');
        } else {
            container.innerHTML = '<p style="text-align: center; grid-column: 1/-1;">No tours available.</p>';
        }
    } catch (error) {
        container.innerHTML = '<p style="text-align: center; grid-column: 1/-1; color: var(--danger);">Error loading tours.</p>';
    }
}

async function loadRestaurants() {
    const container = document.getElementById('restaurantsContainer');
    container.innerHTML = '<div class="loading"><div class="spinner"></div></div>';
    
    try {
        // Fetch from PHP Consumer (same pattern as Tours)
        const response = await fetch(`${CONSUMERS_BASE}/RestaurantConsumer.php`);
        const data = await response.json();
        
        if (data.success && data.data.restaurants.length > 0) {
            container.innerHTML = data.data.restaurants.map(restaurant => `
                <div class="hotel-card">
                    <div class="hotel-card-image">
                        <img src="${restaurant.image_url}" alt="${restaurant.name}">
                        <span class="hotel-card-badge"><i class="ri-restaurant-line"></i> Restaurant</span>
                    </div>
                    <div class="hotel-card-content">
                        <h3 class="hotel-card-title">${restaurant.name}</h3>
                        <p class="hotel-card-location">
                            <i class="ri-map-pin-line"></i>
                            ${restaurant.location}
                        </p>
                        <div class="hotel-card-amenities">
                            <span class="amenity-tag">
                                <i class="ri-restaurant-2-line"></i>
                                ${restaurant.cuisine}
                            </span>
                            <span class="amenity-tag">
                                <i class="ri-money-dollar-circle-line"></i>
                                ${restaurant.price_range}
                            </span>
                        </div>
                        <p class="hotel-card-description">${restaurant.description?.substring(0, 100) || ''}...</p>
                        <div class="hotel-card-footer">
                            <div>
                                <span class="hotel-price">${restaurant.price_range}</span>
                            </div>
                            <div class="card-actions">
                                <button class="btn btn-outline btn-sm" onclick="showDetails('restaurant', '${restaurant.name.replace(/'/g, "\\'")}', '${restaurant.location}', '${(restaurant.description || '').replace(/'/g, "\\'")}', '${restaurant.image_url}', '${restaurant.price_range}')">
                                    <i class="ri-compass-3-line"></i> Explore
                                </button>
                                <button class="btn btn-accent btn-sm" onclick="bookRestaurant(${restaurant.id}, '${restaurant.name.replace(/'/g, "\\'")}')">Reserve</button>
                            </div>
                        </div>
                    </div>
                </div>
            `).join('');
        } else {
            container.innerHTML = '<p style="text-align: center; grid-column: 1/-1;">No restaurants available.</p>';
        }
    } catch (error) {
        container.innerHTML = '<p style="text-align: center; grid-column: 1/-1; color: var(--danger);">Error loading restaurants.</p>';
    }
}

async function loadTaxis() {
    const container = document.getElementById('taxisContainer');
    container.innerHTML = '<div class="loading"><div class="spinner"></div></div>';
    
    try {
        // Fetch from PHP Consumer (same pattern as Tours)
        const response = await fetch(`${CONSUMERS_BASE}/TaxiConsumer.php`);
        const data = await response.json();
        
        if (data.success && data.data.taxis.length > 0) {
            container.innerHTML = data.data.taxis.map(taxi => `
                <div class="hotel-card">
                    <div class="hotel-card-image">
                        <img src="${taxi.image_url}" alt="${taxi.name}">
                        <span class="hotel-card-badge"><i class="ri-taxi-line"></i> Taxi</span>
                    </div>
                    <div class="hotel-card-content">
                        <h3 class="hotel-card-title">${taxi.name}</h3>
                        <p class="hotel-card-location">
                            <i class="ri-map-pin-line"></i>
                            ${taxi.service_area}
                        </p>
                        <div class="hotel-card-amenities">
                            <span class="amenity-tag">
                                <i class="ri-car-line"></i>
                                ${taxi.vehicle_types?.join(', ') || 'Sedan'}
                            </span>
                            <span class="amenity-tag">
                                <i class="ri-time-line"></i>
                                24/7 Service
                            </span>
                        </div>
                        <p class="hotel-card-description">${taxi.description?.substring(0, 100) || ''}...</p>
                        <div class="hotel-card-footer">
                            <div>
                                <span class="hotel-price">From $${taxi.base_fare}</span>
                            </div>
                            <div class="card-actions">
                                <button class="btn btn-outline btn-sm" onclick="showDetails('taxi', '${taxi.name.replace(/'/g, "\\'")}', '${taxi.service_area}', '${(taxi.description || '').replace(/'/g, "\\'")}', '${taxi.image_url}', 'From $${taxi.base_fare}')">
                                    <i class="ri-compass-3-line"></i> Explore
                                </button>
                                <button class="btn btn-accent btn-sm" onclick="bookTaxi(${taxi.id}, '${taxi.name.replace(/'/g, "\\'")}')">Book</button>
                            </div>
                        </div>
                    </div>
                </div>
            `).join('');
        } else {
            container.innerHTML = '<p style="text-align: center; grid-column: 1/-1;">No taxi services available.</p>';
        }
    } catch (error) {
        container.innerHTML = '<p style="text-align: center; grid-column: 1/-1; color: var(--danger);">Error loading taxis.</p>';
    }
}


// Show Details Modal for Tours, Restaurants, Taxis
function showDetails(type, name, location, description, imageUrl, price) {
    // Create or get the details modal
    let modal = document.getElementById('detailsModal');
    
    if (!modal) {
        // Create modal if it doesn't exist
        modal = document.createElement('div');
        modal.id = 'detailsModal';
        modal.className = 'modal-overlay';
        modal.innerHTML = `
            <div class="modal" style="max-width: 600px;">
                <div class="modal-header">
                    <h3 class="modal-title" id="detailsTitle"></h3>
                    <button class="modal-close" onclick="closeModal('detailsModal')">&times;</button>
                </div>
                <div class="modal-body" style="padding: 0;">
                    <div id="detailsImage" style="width: 100%; height: 250px; overflow: hidden;">
                        <img id="detailsImg" src="" alt="" style="width: 100%; height: 100%; object-fit: cover;">
                    </div>
                    <div style="padding: 1.5rem;">
                        <p id="detailsLocation" style="color: var(--gray); margin-bottom: 1rem;">
                            <i class="ri-map-pin-line"></i> <span></span>
                        </p>
                        <p id="detailsPrice" style="font-size: 1.5rem; font-weight: 700; color: var(--accent); margin-bottom: 1rem;"></p>
                        <p id="detailsDescription" style="color: var(--dark-gray); line-height: 1.8;"></p>
                    </div>
                </div>
                <div class="modal-footer">
                    <button class="btn btn-outline" onclick="closeModal('detailsModal')">Close</button>
                </div>
            </div>
        `;
        document.body.appendChild(modal);
    }
    
    // Get icon based on type
    const icons = {
        'hotel': 'ri-hotel-line',
        'tour': 'ri-compass-line',
        'restaurant': 'ri-restaurant-line',
        'taxi': 'ri-taxi-line'
    };
    
    // Populate modal
    document.getElementById('detailsTitle').innerHTML = `<i class="${icons[type] || 'ri-star-line'}"></i> ${name}`;
    document.getElementById('detailsImg').src = imageUrl;
    document.getElementById('detailsImg').alt = name;
    document.querySelector('#detailsLocation span').textContent = location;
    document.getElementById('detailsPrice').textContent = price;
    document.getElementById('detailsDescription').textContent = description || 'No description available.';
    
    // Open modal
    openModal('detailsModal');
}

// External service booking functions - Open modals instead of using prompt()
function bookTour(tourId, tourName) {
    if (!isLoggedIn()) {
        showToast('Please login to book', 'warning');
        openModal('loginModal');
        return;
    }
    
    // Set modal data
    document.getElementById('tourBookingId').value = tourId;
    document.getElementById('tourBookingName').textContent = tourName;
    
    // Set minimum date to today
    const today = new Date().toISOString().split('T')[0];
    document.getElementById('tourBookingDate').min = today;
    document.getElementById('tourBookingDate').value = '';
    document.getElementById('tourBookingParticipants').value = '1';
    
    openModal('tourBookingModal');
}

async function submitTourBooking() {
    const tourId = document.getElementById('tourBookingId').value;
    const tourName = document.getElementById('tourBookingName').textContent;
    const date = document.getElementById('tourBookingDate').value;
    const participants = document.getElementById('tourBookingParticipants').value;
    
    if (!date) {
        showToast('Please select a date', 'error');
        return;
    }
    
    try {
        const response = await fetch(`${CONSUMERS_BASE}/TourConsumer.php`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({
                tour_id: tourId,
                user_id: getUser().id,
                date: date,
                participants: parseInt(participants)
            })
        });
        
        const data = await response.json();
        if (data.success) {
            showToast(`Tour "${tourName}" booked! Ref: ${data.data.booking_reference}`, 'success');
            closeModal('tourBookingModal');
        } else {
            showToast('Booking failed', 'error');
        }
    } catch (error) {
        showToast('Error booking tour', 'error');
    }
}

function bookRestaurant(restaurantId, restaurantName) {
    if (!isLoggedIn()) {
        showToast('Please login to book', 'warning');
        openModal('loginModal');
        return;
    }
    
    // Set modal data
    document.getElementById('restaurantBookingId').value = restaurantId;
    document.getElementById('restaurantBookingName').textContent = restaurantName;
    
    // Set minimum date to today
    const today = new Date().toISOString().split('T')[0];
    document.getElementById('restaurantBookingDate').min = today;
    document.getElementById('restaurantBookingDate').value = '';
    document.getElementById('restaurantBookingTime').value = '';
    document.getElementById('restaurantBookingGuests').value = '2';
    
    openModal('restaurantBookingModal');
}

async function submitRestaurantBooking() {
    const restaurantId = document.getElementById('restaurantBookingId').value;
    const restaurantName = document.getElementById('restaurantBookingName').textContent;
    const date = document.getElementById('restaurantBookingDate').value;
    const time = document.getElementById('restaurantBookingTime').value;
    const guests = document.getElementById('restaurantBookingGuests').value;
    
    if (!date || !time) {
        showToast('Please select date and time', 'error');
        return;
    }
    
    try {
        const response = await fetch(`${CONSUMERS_BASE}/RestaurantConsumer.php`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({
                restaurant_id: restaurantId,
                user_id: getUser().id,
                date: date,
                time: time,
                guests: parseInt(guests)
            })
        });
        
        const data = await response.json();
        if (data.success) {
            showToast(`Table at "${restaurantName}" reserved! Ref: ${data.data.booking_reference}`, 'success');
            closeModal('restaurantBookingModal');
        } else {
            showToast('Booking failed', 'error');
        }
    } catch (error) {
        showToast('Error making reservation', 'error');
    }
}

function bookTaxi(taxiId, taxiName) {
    if (!isLoggedIn()) {
        showToast('Please login to book', 'warning');
        openModal('loginModal');
        return;
    }
    
    // Set modal data
    document.getElementById('taxiBookingId').value = taxiId;
    document.getElementById('taxiBookingName').textContent = taxiName;
    
    // Set minimum date to today
    const today = new Date().toISOString().split('T')[0];
    document.getElementById('taxiBookingDate').min = today;
    document.getElementById('taxiBookingDate').value = '';
    document.getElementById('taxiBookingTime').value = '';
    document.getElementById('taxiBookingPickup').value = '';
    document.getElementById('taxiBookingDropoff').value = '';
    
    openModal('taxiBookingModal');
}

async function submitTaxiBooking() {
    const taxiId = document.getElementById('taxiBookingId').value;
    const taxiName = document.getElementById('taxiBookingName').textContent;
    const pickup = document.getElementById('taxiBookingPickup').value;
    const dropoff = document.getElementById('taxiBookingDropoff').value;
    const date = document.getElementById('taxiBookingDate').value;
    const time = document.getElementById('taxiBookingTime').value;
    
    if (!pickup || !dropoff) {
        showToast('Please enter pickup and dropoff locations', 'error');
        return;
    }
    
    try {
        const response = await fetch(`${CONSUMERS_BASE}/TaxiConsumer.php`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({
                service_id: taxiId,
                user_id: getUser().id,
                pickup_location: pickup,
                dropoff_location: dropoff,
                pickup_date: date,
                pickup_time: time
            })
        });
        
        const data = await response.json();
        if (data.success) {
            showToast(`Taxi booked! Driver: ${data.data.driver_name}, Ref: ${data.data.booking_reference}`, 'success');
            closeModal('taxiBookingModal');
        } else {
            showToast('Booking failed', 'error');
        }
    } catch (error) {
        showToast('Error booking taxi', 'error');
    }
}

// =====================================================
// UI Helpers
// =====================================================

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
        'Airport Shuttle': 'plane',
        'Beach Access': 'anchor',
        'Pet Friendly': 'heart',
        'Fitness Center': 'run',
        'Business Center': 'briefcase',
        'Laundry': 'shirt',
        'Air Conditioning': 'windy',
        'Mini Bar': 'goblet',
        'Concierge': 'user-star'
    };
    return icons[name] || 'star';
}

function openModal(modalId) {
    document.getElementById(modalId).classList.add('active');
}

function closeModal(modalId) {
    document.getElementById(modalId).classList.remove('active');
    const form = document.querySelector(`#${modalId} form`);
    if (form) form.reset();
}

function showToast(message, type = 'success') {
    const container = document.getElementById('toastContainer');
    const toast = document.createElement('div');
    toast.className = `toast ${type}`;
    toast.innerHTML = `
        <i class="ri-${type === 'success' ? 'check' : type === 'error' ? 'error-warning' : 'alert'}-line"></i>
        <span>${message}</span>
    `;
    container.appendChild(toast);
    setTimeout(() => toast.remove(), 5000);
}

function switchTab(tabId) {
    // Update buttons
    document.querySelectorAll('.tab-btn').forEach(btn => {
        btn.classList.toggle('active', btn.dataset.tab === tabId);
    });
    
    // Update content
    document.querySelectorAll('.tab-content').forEach(content => {
        content.classList.toggle('active', content.id === tabId);
    });
    
    // Load data if needed
    if (tabId === 'tours') loadTours();
    if (tabId === 'restaurants') loadRestaurants();
    if (tabId === 'taxis') loadTaxis();
}

// =====================================================
// Initialize
// =====================================================

document.addEventListener('DOMContentLoaded', function() {
    updateAuthUI();
    loadHotels();
    
    // Set min date for booking
    const today = new Date().toISOString().split('T')[0];
    const checkInEl = document.getElementById('bookingCheckIn');
    const checkOutEl = document.getElementById('bookingCheckOut');
    if (checkInEl) checkInEl.min = today;
    if (checkOutEl) checkOutEl.min = today;
    
    // Close modals on outside click
    document.querySelectorAll('.modal-overlay').forEach(modal => {
        modal.addEventListener('click', function(e) {
            if (e.target === this) {
                this.classList.remove('active');
            }
        });
    });
});
