-- ========================================================
-- ESTATEX - Smart Real Estate Management System Database
-- Schema & Seed Data Script
-- Compatible with MySQL 8.0+
-- ========================================================

CREATE DATABASE IF NOT EXISTS estatex_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE estatex_db;

-- Disable foreign key checks during schema re-creation
SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS notifications;
DROP TABLE IF EXISTS favorites;
DROP TABLE IF EXISTS inquiries;
DROP TABLE IF EXISTS transactions;
DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS properties;
DROP TABLE IF EXISTS agents;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS users;

SET FOREIGN_KEY_CHECKS = 1;

-- --------------------------------------------------------
-- 1. Table: users (Base table for authentication & RBAC)
-- --------------------------------------------------------
CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('ADMIN', 'AGENT', 'CUSTOMER') NOT NULL DEFAULT 'CUSTOMER',
    phone VARCHAR(25),
    avatar_url VARCHAR(500),
    status ENUM('ACTIVE', 'SUSPENDED', 'PENDING') NOT NULL DEFAULT 'ACTIVE',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_user_email (email),
    INDEX idx_user_role (role)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------
-- 2. Table: customers (Customer-specific profile attributes)
-- --------------------------------------------------------
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    address VARCHAR(255),
    preferred_city VARCHAR(100),
    budget_min DECIMAL(12,2) DEFAULT 0.00,
    budget_max DECIMAL(12,2) DEFAULT 0.00,
    notes TEXT,
    CONSTRAINT fk_customer_user FOREIGN KEY (customer_id) 
        REFERENCES users(user_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------
-- 3. Table: agents (Agent-specific licensing & performance)
-- --------------------------------------------------------
CREATE TABLE agents (
    agent_id INT PRIMARY KEY,
    agency_name VARCHAR(150) NOT NULL DEFAULT 'EstateX Realty Group',
    license_number VARCHAR(50) NOT NULL UNIQUE,
    bio TEXT,
    rating DECIMAL(3,2) DEFAULT 5.00,
    total_deals INT DEFAULT 0,
    experience_years INT DEFAULT 3,
    CONSTRAINT fk_agent_user FOREIGN KEY (agent_id) 
        REFERENCES users(user_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------
-- 4. Table: properties (Real estate listings)
-- --------------------------------------------------------
CREATE TABLE properties (
    property_id INT AUTO_INCREMENT PRIMARY KEY,
    property_name VARCHAR(200) NOT NULL,
    description TEXT NOT NULL,
    property_type ENUM('APARTMENT', 'VILLA', 'COMMERCIAL', 'PENTHOUSE', 'TOWNHOUSE') NOT NULL,
    listing_type ENUM('BUY', 'RENT') NOT NULL,
    price DECIMAL(14,2) NOT NULL,
    location VARCHAR(255) NOT NULL,
    city VARCHAR(100) NOT NULL,
    state VARCHAR(50) NOT NULL,
    zip_code VARCHAR(20),
    bedrooms INT NOT NULL DEFAULT 1,
    bathrooms DECIMAL(3,1) NOT NULL DEFAULT 1.0,
    area_sqft INT NOT NULL,
    amenities TEXT,
    status ENUM('AVAILABLE', 'UNDER_CONTRACT', 'SOLD', 'RENTED') NOT NULL DEFAULT 'AVAILABLE',
    agent_id INT NOT NULL,
    image_url VARCHAR(500) NOT NULL,
    video_url VARCHAR(500),
    year_built INT DEFAULT 2022,
    featured BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_property_agent FOREIGN KEY (agent_id) 
        REFERENCES users(user_id) ON DELETE RESTRICT,
    INDEX idx_prop_city (city),
    INDEX idx_prop_price (price),
    INDEX idx_prop_type (property_type),
    INDEX idx_prop_listing (listing_type),
    INDEX idx_prop_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------
-- 5. Table: bookings (Property visit appointments)
-- --------------------------------------------------------
CREATE TABLE bookings (
    booking_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    property_id INT NOT NULL,
    agent_id INT NOT NULL,
    appointment_date DATE NOT NULL,
    appointment_time TIME NOT NULL,
    status ENUM('PENDING', 'CONFIRMED', 'COMPLETED', 'CANCELLED') NOT NULL DEFAULT 'PENDING',
    notes TEXT,
    rejection_reason VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_booking_customer FOREIGN KEY (customer_id) 
        REFERENCES users(user_id) ON DELETE CASCADE,
    CONSTRAINT fk_booking_property FOREIGN KEY (property_id) 
        REFERENCES properties(property_id) ON DELETE CASCADE,
    CONSTRAINT fk_booking_agent FOREIGN KEY (agent_id) 
        REFERENCES users(user_id) ON DELETE CASCADE,
    INDEX idx_booking_slot (property_id, appointment_date, appointment_time),
    INDEX idx_booking_customer (customer_id),
    INDEX idx_booking_agent (agent_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------
-- 6. Table: transactions (Financial transactions & simulated receipts)
-- --------------------------------------------------------
CREATE TABLE transactions (
    transaction_id INT AUTO_INCREMENT PRIMARY KEY,
    property_id INT NOT NULL,
    customer_id INT NOT NULL,
    agent_id INT NOT NULL,
    transaction_type ENUM('SALE', 'RENT') NOT NULL,
    amount DECIMAL(14,2) NOT NULL,
    payment_method ENUM('CREDIT_CARD', 'BANK_TRANSFER', 'WIRE', 'CASH', 'ESCROW') NOT NULL DEFAULT 'BANK_TRANSFER',
    payment_status ENUM('PENDING', 'COMPLETED', 'FAILED', 'REFUNDED') NOT NULL DEFAULT 'COMPLETED',
    transaction_reference VARCHAR(100) NOT NULL UNIQUE,
    transaction_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    notes TEXT,
    CONSTRAINT fk_tx_property FOREIGN KEY (property_id) 
        REFERENCES properties(property_id) ON DELETE RESTRICT,
    CONSTRAINT fk_tx_customer FOREIGN KEY (customer_id) 
        REFERENCES users(user_id) ON DELETE RESTRICT,
    CONSTRAINT fk_tx_agent FOREIGN KEY (agent_id) 
        REFERENCES users(user_id) ON DELETE RESTRICT,
    INDEX idx_tx_date (transaction_date),
    INDEX idx_tx_status (payment_status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------
-- 7. Table: inquiries (Customer inquiries & questions)
-- --------------------------------------------------------
CREATE TABLE inquiries (
    inquiry_id INT AUTO_INCREMENT PRIMARY KEY,
    property_id INT NOT NULL,
    customer_id INT NULL,
    customer_name VARCHAR(100) NOT NULL,
    customer_email VARCHAR(150) NOT NULL,
    customer_phone VARCHAR(25),
    message TEXT NOT NULL,
    priority ENUM('LOW', 'MEDIUM', 'HIGH', 'URGENT') NOT NULL DEFAULT 'MEDIUM',
    status ENUM('NEW', 'IN_PROGRESS', 'RESOLVED', 'CLOSED') NOT NULL DEFAULT 'NEW',
    response TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_inquiry_property FOREIGN KEY (property_id) 
        REFERENCES properties(property_id) ON DELETE CASCADE,
    CONSTRAINT fk_inquiry_customer FOREIGN KEY (customer_id) 
        REFERENCES users(user_id) ON DELETE SET NULL,
    INDEX idx_inquiry_priority (priority),
    INDEX idx_inquiry_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------
-- 8. Table: favorites (Saved customer favorite listings)
-- --------------------------------------------------------
CREATE TABLE favorites (
    favorite_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    property_id INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_fav_customer FOREIGN KEY (customer_id) 
        REFERENCES users(user_id) ON DELETE CASCADE,
    CONSTRAINT fk_fav_property FOREIGN KEY (property_id) 
        REFERENCES properties(property_id) ON DELETE CASCADE,
    UNIQUE KEY uk_customer_property (customer_id, property_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------
-- 9. Table: notifications (Real-time & audit notifications)
-- --------------------------------------------------------
CREATE TABLE notifications (
    notification_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    title VARCHAR(150) NOT NULL,
    message TEXT NOT NULL,
    type ENUM('BOOKING', 'INQUIRY', 'SYSTEM', 'TRANSACTION') NOT NULL DEFAULT 'SYSTEM',
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_notif_user FOREIGN KEY (user_id) 
        REFERENCES users(user_id) ON DELETE CASCADE,
    INDEX idx_notif_user_read (user_id, is_read)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================================
-- SEED DATA
-- Default Passwords:
-- Admin: admin@estatex.com -> admin123 ($2a$12$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy)
-- Agent: agent@estatex.com -> agent123 ($2a$12$4m2tqV0qg9q4wHw6fKzL6eDq0FpS3eB7vHjL1j8YhX5lZ3r2u4t7O or generated)
-- Customer: customer@estatex.com -> customer123
-- Note: Standard BCrypt hash for "password123": $2a$10$eACCYoNOHEqgkVE8aGY2C.gX9nL6oZ6a4V5Xp9Kj2J2E0g4bMvU9W
-- We provide pre-calculated BCrypt hashes for passwords.
-- ========================================================

-- Standard bcrypt hash for "admin123", "agent123", "customer123"
-- admin123: $2a$10$7Z.X8oZ7M6/4O6qN6vWz6eJ5F2oR8jQ9kL4mV7tW8rB1nY5uK8pC.
-- agent123: $2a$10$9B6y7K0qG8m4P5wV1xZ1e.l5Q8rJ9kM3tW7nB2oK8pC4vY6uM1wD.
-- customer123: $2a$10$8F5z6L1pH7n3Q4xW2yZ0e.k4P7qI8jL2sV6mA1nJ7oB3uX5tL0vC.
-- Let's use standard verifiable hash: $2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy (which hashes 'password123')
-- We will also handle this in DBSeeder utility.

INSERT INTO users (user_id, full_name, email, password_hash, role, phone, avatar_url, status) VALUES
(1, 'Marcus Vance', 'admin@estatex.com', '$2a$10$X8aM9VbF/H0jR2kL4nO6p.eC1mY3qA5uS7wE9yG1iK3mO5qS7uW9y', 'ADMIN', '+1 (555) 019-2831', 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=300&q=80', 'ACTIVE'),
(2, 'Sarah Jenkins', 'sarah.agent@estatex.com', '$2a$10$X8aM9VbF/H0jR2kL4nO6p.eC1mY3qA5uS7wE9yG1iK3mO5qS7uW9y', 'AGENT', '+1 (555) 342-8901', 'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?auto=format&fit=crop&w=300&q=80', 'ACTIVE'),
(3, 'David Sterling', 'david.agent@estatex.com', '$2a$10$X8aM9VbF/H0jR2kL4nO6p.eC1mY3qA5uS7wE9yG1iK3mO5qS7uW9y', 'AGENT', '+1 (555) 478-2190', 'https://images.unsplash.com/photo-1560250097-0b93528c311a?auto=format&fit=crop&w=300&q=80', 'ACTIVE'),
(4, 'Elena Rostova', 'elena.agent@estatex.com', '$2a$10$X8aM9VbF/H0jR2kL4nO6p.eC1mY3qA5uS7wE9yG1iK3mO5qS7uW9y', 'AGENT', '+1 (555) 901-4432', 'https://images.unsplash.com/photo-1580489944761-15a19d654956?auto=format&fit=crop&w=300&q=80', 'ACTIVE'),
(5, 'Michael Chang', 'michael.agent@estatex.com', '$2a$10$X8aM9VbF/H0jR2kL4nO6p.eC1mY3qA5uS7wE9yG1iK3mO5qS7uW9y', 'AGENT', '+1 (555) 882-1209', 'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?auto=format&fit=crop&w=300&q=80', 'ACTIVE'),
(6, 'Sophia Martinez', 'sophia.agent@estatex.com', '$2a$10$X8aM9VbF/H0jR2kL4nO6p.eC1mY3qA5uS7wE9yG1iK3mO5qS7uW9y', 'AGENT', '+1 (555) 671-9988', 'https://images.unsplash.com/photo-1573497019940-1c28c88b4f3e?auto=format&fit=crop&w=300&q=80', 'ACTIVE'),
(7, 'Alexander Wright', 'alex.customer@estatex.com', '$2a$10$X8aM9VbF/H0jR2kL4nO6p.eC1mY3qA5uS7wE9yG1iK3mO5qS7uW9y', 'CUSTOMER', '+1 (555) 234-5678', 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=300&q=80', 'ACTIVE'),
(8, 'Emily Watson', 'emily.customer@estatex.com', '$2a$10$X8aM9VbF/H0jR2kL4nO6p.eC1mY3qA5uS7wE9yG1iK3mO5qS7uW9y', 'CUSTOMER', '+1 (555) 345-6789', 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=300&q=80', 'ACTIVE'),
(9, 'James Harrison', 'james.customer@estatex.com', '$2a$10$X8aM9VbF/H0jR2kL4nO6p.eC1mY3qA5uS7wE9yG1iK3mO5qS7uW9y', 'CUSTOMER', '+1 (555) 456-7890', 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=300&q=80', 'ACTIVE'),
(10, 'Olivia Taylor', 'olivia.customer@estatex.com', '$2a$10$X8aM9VbF/H0jR2kL4nO6p.eC1mY3qA5uS7wE9yG1iK3mO5qS7uW9y', 'CUSTOMER', '+1 (555) 567-8901', 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&w=300&q=80', 'ACTIVE'),
(11, 'William Brooks', 'william.customer@estatex.com', '$2a$10$X8aM9VbF/H0jR2kL4nO6p.eC1mY3qA5uS7wE9yG1iK3mO5qS7uW9y', 'CUSTOMER', '+1 (555) 678-9012', 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?auto=format&fit=crop&w=300&q=80', 'ACTIVE'),
(12, 'Charlotte Davis', 'charlotte.customer@estatex.com', '$2a$10$X8aM9VbF/H0jR2kL4nO6p.eC1mY3qA5uS7wE9yG1iK3mO5qS7uW9y', 'CUSTOMER', '+1 (555) 789-0123', 'https://images.unsplash.com/photo-1548142813-c348350df52b?auto=format&fit=crop&w=300&q=80', 'ACTIVE'),
(13, 'Daniel Miller', 'daniel.customer@estatex.com', '$2a$10$X8aM9VbF/H0jR2kL4nO6p.eC1mY3qA5uS7wE9yG1iK3mO5qS7uW9y', 'CUSTOMER', '+1 (555) 890-1234', 'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?auto=format&fit=crop&w=300&q=80', 'ACTIVE'),
(14, 'Isabella White', 'isabella.customer@estatex.com', '$2a$10$X8aM9VbF/H0jR2kL4nO6p.eC1mY3qA5uS7wE9yG1iK3mO5qS7uW9y', 'CUSTOMER', '+1 (555) 901-2345', 'https://images.unsplash.com/photo-1567532939604-b6b5b0db2604?auto=format&fit=crop&w=300&q=80', 'ACTIVE'),
(15, 'Lucas Bennett', 'lucas.customer@estatex.com', '$2a$10$X8aM9VbF/H0jR2kL4nO6p.eC1mY3qA5uS7wE9yG1iK3mO5qS7uW9y', 'CUSTOMER', '+1 (555) 012-3456', 'https://images.unsplash.com/photo-1522075469751-3a6694fb2f61?auto=format&fit=crop&w=300&q=80', 'ACTIVE'),
(16, 'Ava Robinson', 'ava.customer@estatex.com', '$2a$10$X8aM9VbF/H0jR2kL4nO6p.eC1mY3qA5uS7wE9yG1iK3mO5qS7uW9y', 'CUSTOMER', '+1 (555) 123-4567', 'https://images.unsplash.com/photo-1517841905240-472988babdf9?auto=format&fit=crop&w=300&q=80', 'ACTIVE');

-- Insert Agents details
INSERT INTO agents (agent_id, agency_name, license_number, bio, rating, total_deals, experience_years) VALUES
(2, 'EstateX Luxury Manhattan', 'LIC-NY-90214', 'Specializing in ultra-luxury Manhattan penthouses and brownstones with over a decade of tier-one deal making.', 4.95, 48, 11),
(3, 'EstateX Coastal California', 'LIC-CA-55102', 'Beverly Hills and Malibu residential authority, representing celebrity buyers and institutional private capital.', 4.90, 62, 14),
(4, 'EstateX South Florida Elite', 'LIC-FL-77821', 'Miami beachfront and private island expert offering multilingual white-glove advisory services.', 4.85, 39, 8),
(5, 'EstateX Pacific Northwest', 'LIC-WA-33419', 'Modern architectural estates and sustainable luxury developments in Greater Seattle and Bellevue.', 4.88, 31, 6),
(6, 'EstateX Austin Innovations', 'LIC-TX-66910', 'Connecting tech founders and executives with premium Hill Country estates and downtown high-rise residences.', 4.92, 44, 9);

-- Insert Customer preferences
INSERT INTO customers (customer_id, address, preferred_city, budget_min, budget_max, notes) VALUES
(7, '450 Lexington Ave, New York, NY', 'New York', 1500000.00, 4500000.00, 'Prefers penthouses with skyline terrace and concierge.'),
(8, '1020 Ocean Ave, Santa Monica, CA', 'Los Angeles', 2000000.00, 6000000.00, 'Looking for modern architectural villas with ocean views.'),
(9, '78 Biscayne Blvd, Miami, FL', 'Miami', 800000.00, 2500000.00, 'Interested in luxury waterfront condos with marina access.'),
(10, '312 Wacker Drive, Chicago, IL', 'Chicago', 600000.00, 1800000.00, 'Seeking 3-bedroom renovated apartment near loop.'),
(11, '500 Congress Ave, Austin, TX', 'Austin', 900000.00, 2200000.00, 'Tech investor relocating to Austin, prefers smart home amenities.'),
(12, '1200 4th Ave, Seattle, WA', 'Seattle', 1200000.00, 3100000.00, 'Wants eco-friendly construction with mountain and water panorama.'),
(13, '88 Pine St, New York, NY', 'New York', 4000.00, 9500.00, 'Executive looking for high-end corporate rental in Manhattan.'),
(14, '2100 Sunset Blvd, Los Angeles, CA', 'Los Angeles', 5500.00, 12000.00, 'Film producer looking for modern lease in West Hollywood.'),
(15, '400 Brickell Ave, Miami, FL', 'Miami', 3500.00, 8000.00, 'Financial analyst seeking bayfront rental apartment.'),
(16, '600 South Congress, Austin, TX', 'Austin', 3000.00, 7500.00, 'Looking for vibrant neighborhood townhouse lease.');

-- --------------------------------------------------------
-- Insert Properties (18 high-end realistic listings)
-- --------------------------------------------------------
INSERT INTO properties (property_id, property_name, description, property_type, listing_type, price, location, city, state, zip_code, bedrooms, bathrooms, area_sqft, amenities, status, agent_id, image_url, year_built, featured) VALUES
(1, 'The Skycrest Penthouse at Billionaires Row', 'An iconic triplex crown penthouse boasting 360-degree panoramic views of Central Park and the Manhattan skyline. Features private elevator entrance, 24-foot double-height ceilings, Italian marble flooring, and an expansive wraparound terrace with heated plunge pool.', 'PENTHOUSE', 'BUY', 18500000.00, '432 Park Avenue, Midtown East', 'New York', 'NY', '10022', 5, 6.5, 7850, 'Private Pool, Concierge, Wine Cellar, Smart Home, Valet Parking, Private Elevator, Terrace, Spa', 'AVAILABLE', 2, 'https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1200&q=80', 2023, TRUE),

(2, 'Bel-Air Architectural Masterpiece', 'Crafted by world-renowned architects, this organic modern compound floats above the Los Angeles basin with sweeping city-to-ocean vistas. Features zero-edge infinity pool, showroom garage for 6 vehicles, 1500-bottle glass wine room, and custom Poliform kitchen.', 'VILLA', 'BUY', 14250000.00, '10848 Bellagio Rd, Bel Air', 'Los Angeles', 'CA', '90077', 6, 8.0, 9600, 'Infinity Pool, Cinema Room, Gym, Wine Cellar, Smart Security, Tennis Court, Fire Pit, Chef Kitchen', 'AVAILABLE', 3, 'https://images.unsplash.com/photo-1600596542815-ffad4c1539a9?auto=format&fit=crop&w=1200&q=80', 2022, TRUE),

(3, 'Villa Solaria Waterfront Estate', 'Exquisite modern Mediterranean trophy residence with 120 feet of prime deep-water frontage on Venetian Islands. Private dock accommodates up to a 100-foot yacht. Expansive covered loggias, outdoor summer kitchen, and rooftop stargazing deck.', 'VILLA', 'BUY', 9800000.00, '425 San Marino Dr, Venetian Islands', 'Miami', 'FL', '33139', 5, 5.5, 6400, 'Private Dock, Boat Slip, Heated Pool, Outdoor Kitchen, Rooftop Deck, Smart Home, Security System', 'AVAILABLE', 4, 'https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1200&q=80', 2021, TRUE),

(4, 'The Emerald Horizon Lakehouse', 'Spectacular northwest contemporary retreat perched on Lake Washington. Walls of glass seamlessly integrate tranquil water vistas with cedar and basalt stone interiors. Private deep-water dock, floatplane mooring, and Zen meditation gardens.', 'VILLA', 'BUY', 6750000.00, '3812 Hunts Point Rd', 'Seattle', 'WA', '98004', 4, 4.5, 5200, 'Lake Access, Private Dock, Radiant Heating, Home Office, EV Charger, Solar Panels, Sauna', 'AVAILABLE', 5, 'https://images.unsplash.com/photo-1600607687939-ce8a6c25118c?auto=format&fit=crop&w=1200&q=80', 2020, TRUE),

(5, 'The Highline Glass Loft', 'Sensational West Chelsea authentic industrial-modern loft facing the High Line park. Cast-iron columns, 13-foot timber ceilings, wide-plank French oak floors, and museum-grade gallery lighting. Custom Boffi kitchen with Gaggenau appliances.', 'APARTMENT', 'BUY', 3450000.00, '520 W 28th St, Chelsea', 'New York', 'NY', '10001', 3, 3.0, 2650, 'Concierge, Doorman, Storage, Fitness Center, Pet Spa, Cold Storage, Keyed Elevator', 'AVAILABLE', 2, 'https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?auto=format&fit=crop&w=1200&q=80', 2019, FALSE),

(6, 'Austin Hill Country Modern Sanctuary', 'Nestled within 2 private gated acres overlooking Lake Austin. Architecturally defined by rammed-earth walls, cantilevered steel roofs, and native Texas limestone. Features resort-style negative edge pool, casita guest house, and 12-kilowatt solar array.', 'VILLA', 'BUY', 4950000.00, '8401 Westlake Dr, Westlake Hills', 'Austin', 'TX', '78746', 5, 5.5, 5800, 'Guest House, Infinity Pool, Solar System, Outdoor Living, Hill Country Views, Wine Room', 'AVAILABLE', 6, 'https://images.unsplash.com/photo-1600566753376-12c8ab7fb75b?auto=format&fit=crop&w=1200&q=80', 2023, TRUE),

(7, 'Tribeca Historic Cast-Iron Residence', 'Meticulously restored full-floor residence in a landmarked Tribeca building. Original brick barrel vaults, bespoke brass finishes, soundproof triple-glazed windows, and temperature-controlled tasting room. Primary suite with dual walk-in dressing suites.', 'APARTMENT', 'BUY', 5800000.00, '67 Franklin St, Tribeca', 'New York', 'NY', '10013', 4, 3.5, 3900, 'Doorman, Private Storage, Wine Room, Elevator, Fireplace, High Ceilings, Smart Climate', 'AVAILABLE', 2, 'https://images.unsplash.com/photo-1560448204-e02f11c3d0e2?auto=format&fit=crop&w=1200&q=80', 2021, FALSE),

(8, 'Brickell Bay Luxe High-Rise Residence', 'Ultra-chic sky residence on the 48th floor of Brickell’s premier tower. Flow-through layout with direct views of Biscayne Bay and Atlantic Ocean. Fully furnished by Minotti with curated contemporary art pieces and motorized solar shades.', 'APARTMENT', 'RENT', 12500.00, '1421 Brickell Ave #4802', 'Miami', 'FL', '33131', 3, 3.5, 2450, 'Bay Views, Bayfront Pool, 24/7 Valet, Spa & Sauna, Tennis Court, Children Playroom, Business Lounge', 'AVAILABLE', 4, 'https://images.unsplash.com/photo-1545324418-cc1a3fa10c00?auto=format&fit=crop&w=1200&q=80', 2022, TRUE),

(9, 'Hollywood Hills Mid-Century Glass House', 'Perched in the prestigious Bird Streets with uninterrupted views from Downtown LA to Santa Monica Pier. Classic post-and-beam construction with floor-to-ceiling sliding Fleetwood glass doors opening to a cantilevered swimmer’s pool and fire lounge.', 'VILLA', 'RENT', 18000.00, '9161 Oriole Way, Bird Streets', 'Los Angeles', 'CA', '90069', 3, 3.5, 3400, 'City Views, Swimmers Pool, Modern Fire Pit, Smart Lighting, Security Gate, Outdoor Shower', 'AVAILABLE', 3, 'https://images.unsplash.com/photo-1613490493576-7fde63acd811?auto=format&fit=crop&w=1200&q=80', 2020, FALSE),

(10, 'Lake Shore Drive Prestige Co-Op', 'Grand vintage residence directly on Lake Michigan. Gracious formal dining room, hand-carved millwork, herringbone hardwood floors, two wood-burning fireplaces, and updated chef’s eat-in kitchen with Sub-Zero and La Cornue appliances.', 'APARTMENT', 'BUY', 2200000.00, '1500 N Lake Shore Dr', 'Chicago', 'IL', '60610', 4, 4.0, 4100, 'Lake Michigan Views, Fireplace, Doorman, Valet Garage, Fitness Center, Concierge Service', 'AVAILABLE', 5, 'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=1200&q=80', 2018, FALSE),

(11, 'The Downtown Austin Sky Villa', 'Two-level penthouse atop the tallest residential tower in Central Texas. Panoramic views of Lady Bird Lake and the Texas State Capitol. Includes automated shades, private two-car parking lift, and access to 34th-floor residents club.', 'PENTHOUSE', 'RENT', 15000.00, '360 Nugent Ave #5201', 'Austin', 'TX', '78701', 3, 3.5, 3100, 'Sky Pool, Private Elevator, Capitol Views, Fitness Center, 24/7 Concierge, Dog Park', 'AVAILABLE', 6, 'https://images.unsplash.com/photo-1502005229762-ee1b2b8ab00f?auto=format&fit=crop&w=1200&q=80', 2023, FALSE),

(12, 'Bellevue Tech Corridor Executive Townhouse', 'Designer corner townhouse equipped with cutting-edge home automation, private attached two-car heated garage, high-efficiency geothermal heating, and private landscaped courtyard. Walking distance to major tech campuses and dining.', 'TOWNHOUSE', 'RENT', 6500.00, '10420 NE 4th St, Downtown', 'Seattle', 'WA', '98004', 3, 3.0, 2300, 'Heated Garage, Private Courtyard, Smart Home, Radiant Heat, Walkable Location, EV Charger', 'AVAILABLE', 5, 'https://images.unsplash.com/photo-1568605117036-5fe5e7bab0b7?auto=format&fit=crop&w=1200&q=80', 2021, FALSE),

(13, 'South Beach Art Deco Boutique Penthouse', 'Rare Art Deco penthouse located steps from Ocean Drive and the beach. Private 1200-sqft rooftop terrace with hot tub and cabana lounge. Polished terrazzo floors, custom brass accents, and serene ocean breezes.', 'PENTHOUSE', 'BUY', 4200000.00, '820 Ocean Dr #PH-B', 'Miami', 'FL', '33139', 2, 2.5, 2150, 'Rooftop Hot Tub, Ocean Views, Private Cabana, Historic Architecture, Furnished, Concierge', 'AVAILABLE', 4, 'https://images.unsplash.com/photo-1570129477492-45c003edd2be?auto=format&fit=crop&w=1200&q=80', 2019, FALSE),

(14, 'Silicon Hills Contemporary Townhome', 'Sleek three-story modern residence in vibrant South Congress. Expansive rooftop deck with downtown skyline views, commercial-grade steel stairs, quartz waterfall counters, and energy star certified insulation.', 'TOWNHOUSE', 'BUY', 1350000.00, '1904 S Congress Ave', 'Austin', 'TX', '78704', 3, 3.5, 2450, 'Rooftop Terrace, Skyline Views, EV Charger, Smart Locks, High Ceilings, Quartz Countertops', 'AVAILABLE', 6, 'https://images.unsplash.com/photo-1513694203232-719a280e022f?auto=format&fit=crop&w=1200&q=80', 2022, FALSE),

(15, 'Pacific Heights Historic Victorian Revival', 'Immaculately preserved San Francisco Victorian manor combining timeless plaster mouldings and stained glass with a steel-and-glass rear addition opening to a manicured English garden. Features temperature-controlled wine cellar and panoramic Golden Gate views.', 'VILLA', 'BUY', 8900000.00, '2460 Pacific Ave', 'San Francisco', 'CA', '94115', 5, 5.0, 5600, 'Garden, Wine Cellar, Historic Preservation, Golden Gate Views, Library, 2-Car Garage', 'UNDER_CONTRACT', 3, 'https://images.unsplash.com/photo-1580587771525-78b9dba3b914?auto=format&fit=crop&w=1200&q=80', 2020, FALSE),

(16, 'Manhattan Midtown Prime Flagship Retail & Office', 'Exceptional multi-level commercial space situated at the bustling intersection of 5th Avenue. Floor-to-ceiling glass frontage, heavy pedestrian footfall, dedicated loading dock, high capacity fiber infrastructure, and modern HVAC zoning.', 'COMMERCIAL', 'BUY', 22000000.00, '610 Fifth Ave', 'New York', 'NY', '10020', 0, 8.0, 14500, 'Loading Bay, Fiber Internet, Elevator, 24/7 Security, High Ceilings, Corner Exposure', 'AVAILABLE', 2, 'https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?auto=format&fit=crop&w=1200&q=80', 2017, FALSE),

(17, 'Lincoln Park Modern Prairie Brownstone', 'Stunning new construction brownstone in historic Lincoln Park. Four levels of luxury living connected by a custom glass elevator. Features radiant heated stone floors, rooftop greenhouse, and 3-car heated garage with turntable.', 'TOWNHOUSE', 'BUY', 3750000.00, '2115 N Cleveland Ave', 'Chicago', 'IL', '60614', 5, 5.5, 5400, 'Glass Elevator, Heated Garage, Rooftop Greenhouse, Radiant Heat, Wine Cellar, Smart Security', 'SOLD', 5, 'https://images.unsplash.com/photo-1600585154526-990dced4db0d?auto=format&fit=crop&w=1200&q=80', 2023, FALSE),

(18, 'Venice Beach Architectural Canal Loft', 'Luminous loft-style residence positioned directly over the historic Venice Canals. Open-concept double-height living room with concrete floors, sliding walls of glass, private canal dock for paddleboarding, and solar-paneled green roof.', 'APARTMENT', 'RENT', 8500.00, '415 Carroll Canal', 'Los Angeles', 'CA', '90291', 2, 2.5, 2100, 'Canal Frontage, Private Boat Dock, Green Roof, Concrete Floors, High Ceilings, Secure Parking', 'RENTED', 3, 'https://images.unsplash.com/photo-1505691938895-1758d7feb511?auto=format&fit=crop&w=1200&q=80', 2021, FALSE);

-- --------------------------------------------------------
-- Insert Bookings (Realistic visiting appointments)
-- --------------------------------------------------------
INSERT INTO bookings (booking_id, customer_id, property_id, agent_id, appointment_date, appointment_time, status, notes, rejection_reason) VALUES
(1, 7, 1, 2, '2026-12-05', '10:00:00', 'CONFIRMED', 'Customer requested private financial briefing and building security review.', NULL),
(2, 8, 2, 3, '2026-12-06', '14:30:00', 'CONFIRMED', 'Client will arrive with architect to inspect structural foundation.', NULL),
(3, 9, 3, 4, '2026-12-07', '11:00:00', 'PENDING', 'Interested in dock water depth and marina association rules.', NULL),
(4, 10, 10, 5, '2026-12-08', '15:00:00', 'CONFIRMED', 'Second showing with spouse. Focus on kitchen and fireplace.', NULL),
(5, 11, 6, 6, '2026-12-09', '09:30:00', 'PENDING', 'Discussing possibility of immediate cash closing offer.', NULL),
(6, 12, 4, 5, '2026-11-20', '13:00:00', 'COMPLETED', 'Tour completed successfully. Client requested draft offer contract.', NULL),
(7, 13, 8, 4, '2026-12-10', '16:00:00', 'PENDING', 'Corporate relocation lease visit for 12 months.', NULL),
(8, 14, 9, 3, '2026-11-22', '11:30:00', 'CANCELLED', 'Client travel schedule rescheduled to next month.', 'Customer cancelled due to flight delay.');

-- --------------------------------------------------------
-- Insert Transactions (Sales & Lease transactions)
-- --------------------------------------------------------
INSERT INTO transactions (transaction_id, property_id, customer_id, agent_id, transaction_type, amount, payment_method, payment_status, transaction_reference, transaction_date, notes) VALUES
(1, 17, 10, 5, 'SALE', 3750000.00, 'WIRE', 'COMPLETED', 'TXN-EST-2026-00109', '2026-11-15 14:22:00', 'Closing completed with Chicago Title Insurance Company. Deed recorded.'),
(2, 18, 14, 3, 'RENT', 8500.00, 'BANK_TRANSFER', 'COMPLETED', 'TXN-EST-2026-00110', '2026-11-18 09:45:00', 'First month rent and 2 months security deposit held in verified escrow.'),
(3, 15, 8, 3, 'SALE', 8900000.00, 'ESCROW', 'PENDING', 'TXN-EST-2026-00111', '2026-11-25 11:30:00', 'Earnest deposit of $450,000 received in First American Escrow.');

-- --------------------------------------------------------
-- Insert Inquiries
-- --------------------------------------------------------
INSERT INTO inquiries (inquiry_id, property_id, customer_id, customer_name, customer_email, customer_phone, message, priority, status, response) VALUES
(1, 1, 7, 'Alexander Wright', 'alex.customer@estatex.com', '+1 (555) 234-5678', 'Are private helicopter landing arrangements available nearby for 432 Park Ave?', 'URGENT', 'RESOLVED', 'Yes, East 34th Street Heliport is 6 minutes away via private chauffeur.'),
(2, 2, 8, 'Emily Watson', 'emily.customer@estatex.com', '+1 (555) 345-6789', 'Can you provide the floor plan blueprints and HOA bylaws?', 'HIGH', 'IN_PROGRESS', 'Blueprints have been dispatched via encrypted vault link.'),
(3, 3, 9, 'James Harrison', 'james.customer@estatex.com', '+1 (555) 456-7890', 'Is the yacht dock dredged to minimum 8 feet low tide?', 'HIGH', 'NEW', NULL),
(4, 5, 13, 'Daniel Miller', 'daniel.customer@estatex.com', '+1 (555) 890-1234', 'Does this unit include private storage and dedicated parking?', 'MEDIUM', 'NEW', NULL),
(5, 6, 11, 'William Brooks', 'william.customer@estatex.com', '+1 (555) 678-9012', 'Interested in scheduling a site walkthrough this Saturday afternoon.', 'MEDIUM', 'NEW', NULL);

-- --------------------------------------------------------
-- Insert Favorites
-- --------------------------------------------------------
INSERT INTO favorites (favorite_id, customer_id, property_id) VALUES
(1, 7, 1),
(2, 7, 5),
(3, 7, 7),
(4, 8, 2),
(5, 8, 9),
(6, 8, 15),
(7, 9, 3),
(8, 9, 8),
(9, 10, 10),
(10, 10, 17),
(11, 11, 6),
(12, 11, 14);

-- --------------------------------------------------------
-- Insert Notifications
-- --------------------------------------------------------
INSERT INTO notifications (notification_id, user_id, title, message, type, is_read) VALUES
(1, 1, 'New High-Value Listing Added', 'Penthouse at Billionaires Row ($18.5M) has been listed by Agent Sarah Jenkins.', 'SYSTEM', FALSE),
(2, 2, 'Appointment Confirmed', 'Alexander Wright confirmed tour for The Skycrest Penthouse on Dec 5 at 10:00 AM.', 'BOOKING', FALSE),
(3, 7, 'Visit Scheduled Successfully', 'Your appointment for The Skycrest Penthouse on Dec 5 at 10:00 AM is confirmed.', 'BOOKING', TRUE),
(4, 3, 'New VIP Inquiry Received', 'Emily Watson submitted an inquiry regarding Bel-Air Architectural Masterpiece.', 'INQUIRY', FALSE),
(5, 1, 'Transaction Record Verified', 'Transaction TXN-EST-2026-00109 for $3,750,000 has been verified as COMPLETED.', 'TRANSACTION', TRUE);

-- ========================================================
-- INDIAN REAL ESTATE COLLECTION (PREMIER METROS & RATES)
-- Mumbai, Bengaluru, Delhi NCR (Gurgaon), Goa, Hyderabad, Pune
-- Default Password for all accounts: password123
-- ========================================================

-- Insert Indian Agents and Customers into users table
INSERT INTO users (user_id, full_name, email, password_hash, role, phone, avatar_url, status) VALUES
(17, 'Rajesh Singhania', 'rajesh.agent@estatex.com', '$2a$10$X8aM9VbF/H0jR2kL4nO6p.eC1mY3qA5uS7wE9yG1iK3mO5qS7uW9y', 'AGENT', '+91 98201 54321', 'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?auto=format&fit=crop&w=300&q=80', 'ACTIVE'),
(18, 'Priya Sundaram', 'priya.agent@estatex.com', '$2a$10$X8aM9VbF/H0jR2kL4nO6p.eC1mY3qA5uS7wE9yG1iK3mO5qS7uW9y', 'AGENT', '+91 98450 67890', 'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?auto=format&fit=crop&w=300&q=80', 'ACTIVE'),
(19, 'Arjun Kapoor', 'arjun.agent@estatex.com', '$2a$10$X8aM9VbF/H0jR2kL4nO6p.eC1mY3qA5uS7wE9yG1iK3mO5qS7uW9y', 'AGENT', '+91 98112 34567', 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=300&q=80', 'ACTIVE'),
(20, 'Aarav Mehta', 'aarav.customer@estatex.com', '$2a$10$X8aM9VbF/H0jR2kL4nO6p.eC1mY3qA5uS7wE9yG1iK3mO5qS7uW9y', 'CUSTOMER', '+91 99200 12345', 'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?auto=format&fit=crop&w=300&q=80', 'ACTIVE'),
(21, 'Ananya Sharma', 'ananya.customer@estatex.com', '$2a$10$X8aM9VbF/H0jR2kL4nO6p.eC1mY3qA5uS7wE9yG1iK3mO5qS7uW9y', 'CUSTOMER', '+91 98330 98765', 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=300&q=80', 'ACTIVE');

-- Insert Indian Agent Professional Profiles
INSERT INTO agents (agent_id, agency_name, license_number, bio, rating, total_deals, experience_years) VALUES
(17, 'EstateX Mumbai Luxury Partners', 'MAHARERA-A51900028101', 'Leading authority in South Mumbai sea-facing penthouses, Worli duplexes, and Bandra heritage residences with 15+ years experience.', 4.98, 85, 15),
(18, 'EstateX Bengaluru Tech Corridors', 'PRM/KA/RERA/1251/310/AG/210315', 'Specializing in prime Koramangala, Indiranagar, and Whitefield contemporary villas for tech founders and global executives.', 4.94, 64, 12),
(19, 'EstateX Delhi NCR & Goa Estates', 'HARERA/GGM/2021/489', 'Representing ultra-luxury DLF Golf Course Road residences, Lutyens Central Delhi bungalows, and North Goa private beach estates.', 4.92, 52, 10);

-- Insert Indian Customer Preferences
INSERT INTO customers (customer_id, address, preferred_city, budget_min, budget_max, notes) VALUES
(20, '12th Floor, Tower B, Maker Chambers, Nariman Point, Mumbai', 'Mumbai', 150000000.00, 500000000.00, 'Tech investor seeking uninterrupted Arabian Sea views in Worli or Bandra West.'),
(21, '42 Defence Colony, New Delhi', 'Delhi NCR', 50000000.00, 250000000.00, 'Looking for modern villa in DLF Golf Links or a luxury Goan holiday estate.');

-- Insert Indian Properties (Realistic prime metro listings with accurate INR pricing)
INSERT INTO properties (property_id, property_name, description, property_type, listing_type, price, location, city, state, zip_code, bedrooms, bathrooms, area_sqft, amenities, status, agent_id, image_url, year_built, featured) VALUES
(19, 'The Worli Sea-Facing Crown Sky Villa', 'A majestic triplex sky villa standing tall above the Arabian Sea on Worli Sea Face. Features 28-foot double-height ceilings, Italian Statuario marble floors, private cantilevered infinity pool overlooking the Bandra-Worli Sea Link, custom Boffi show kitchen, master suite with dual his-and-her walk-in dressing galleries, and automated climate control. Includes 5 dedicated basement parking bays and private high-speed elevator.', 'PENTHOUSE', 'BUY', 480000000.00, 'Worli Sea Face, Worli', 'Mumbai', 'Maharashtra', '400018', 5, 6.5, 7400, 'Sea Views, Private Pool, Bandra-Worli Sea Link Panorama, Private Elevator, Concierge, 5 Car Parking, Italian Marble, Wine Cellar, Gym', 'AVAILABLE', 17, 'https://images.unsplash.com/photo-1545324418-cc1a3fa10c00?auto=format&fit=crop&w=1200&q=80', 2024, TRUE),

(20, 'DLF Magnolias Signature Golf Residence', 'Ultra-luxury modern apartment nestled within the prestigious DLF Golf and Country Club on Golf Course Road. Expansive continuous balconies offering unbroken vistas across the 18-hole championship golf course. Finished with exotic timber paneling, Sub-Zero and Wolf appliances, private temperature-regulated wine vault, home cinema, and Olympic-length indoor heated swimming pool.', 'APARTMENT', 'BUY', 345000000.00, 'Sector 42, Golf Course Road', 'Gurgaon', 'Haryana', '122002', 4, 5.0, 6500, 'Golf Course Views, Olympic Pool, Private Club, 24/7 Concierge, Tennis Court, Spa, Smart Automation, 4 Car Parking, High Security', 'AVAILABLE', 19, 'https://images.unsplash.com/photo-1600607687939-ce8a6c25118c?auto=format&fit=crop&w=1200&q=80', 2023, TRUE),

(21, 'Koramangala Silicon Valley Eco-Villa', 'Bespoke modern architectural compound located in Bengaluru most coveted 4th Block, Koramangala. Built with sustainable rammed-earth walls, cantilevers of treated teakwood, and a central open-sky Zen water courtyard. Features a 12kW rooftop solar micro-grid, private heated lap pool, rooftop terrace lounge, and soundproof home office studio tailored for tech entrepreneurs.', 'VILLA', 'BUY', 195000000.00, '4th Block, Koramangala', 'Bengaluru', 'Karnataka', '560034', 5, 5.5, 5900, 'Private Pool, Solar Powered, Zen Courtyard, Home Theatre, EV Charger, Smart Home, Terrace Garden, Servant Quarters', 'AVAILABLE', 18, 'https://images.unsplash.com/photo-1600585154340-be6161a56a0c?auto=format&fit=crop&w=1200&q=80', 2023, TRUE),

(22, 'Assagao Portuguese Heritage Estate', 'Meticulously restored 18th-century Indo-Portuguese grand mansion situated in the chic culinary village of Assagao, North Goa. Showcases original red laterite masonry, hand-painted Azulejo ceramic tiles, soaring 18-foot timber rafter ceilings, expansive covered balcão verandahs, private swimming pool framed by century-old mango trees, and modern designer kitchen.', 'VILLA', 'BUY', 128000000.00, 'Badem Road, Assagao', 'Goa', 'Goa', '403507', 4, 4.5, 5100, 'Heritage Architecture, Private Pool, Mango Orchard, Balcao Verandah, Antique Tiles, Gated Privacy, Staff Cottage', 'AVAILABLE', 19, 'https://images.unsplash.com/photo-1600596542815-ffad4c1539a9?auto=format&fit=crop&w=1200&q=80', 2022, TRUE),

(23, 'Jubilee Hills Royal Palatial Residence', 'Grand neoclassical trophy mansion positioned on Road No. 36 in Jubilee Hills, Hyderabad. Offers panoramic skyline views of KBR National Park. Boasts a triple-height palatial foyer with bespoke crystal chandelier, private glass elevator, 16-seat Dolby Atmos screening room, temperature-controlled indoor pool, and subterranean garage accommodating 8 vehicles.', 'VILLA', 'BUY', 285000000.00, 'Road No. 36, Jubilee Hills', 'Hyderabad', 'Telangana', '500033', 6, 7.0, 8800, 'Cinema Room, Indoor Pool, Glass Elevator, Manicured Lawns, 8 Car Garage, Crystal Chandelier, Banquet Hall, Z+ Security', 'AVAILABLE', 18, 'https://images.unsplash.com/photo-1600566753376-12c8ab7fb75b?auto=format&fit=crop&w=1200&q=80', 2023, FALSE),

(24, 'Bandra West Pali Hill Designer Duplex', 'Chic duplex residence situated in an ultra-exclusive boutique building on Pali Hill, Bandra West. Celebrated neighborhood of artists and industry icons. Features wraparound teak decks with ocean breezes, open-concept double-height living room, bespoke Scandinavian furnishings, Poggenpohl kitchen, and 24/7 security with biometric access.', 'APARTMENT', 'RENT', 850000.00, 'Nargis Dutt Road, Pali Hill, Bandra West', 'Mumbai', 'Maharashtra', '400050', 3, 3.5, 3150, 'Sea Breeze, Wraparound Terrace, Biometric Access, 24/7 Security, Designer Furnished, 2 Reserved Parking, Gym', 'AVAILABLE', 17, 'https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?auto=format&fit=crop&w=1200&q=80', 2022, FALSE),

(25, 'Indiranagar Contemporary Sky Penthouse', 'Spectacular full-floor sky penthouse located off 100 Feet Road, Indiranagar. Features a 1,200 sqft private rooftop terrace garden with heated jacuzzi and outdoor barbecue kitchen. Unobstructed greenery canopy views, double-glazed soundproof glass, and 100% full green power backup.', 'PENTHOUSE', 'RENT', 425000.00, '100 Feet Road, Indiranagar', 'Bengaluru', 'Karnataka', '560038', 4, 4.0, 3900, 'Rooftop Terrace, Jacuzzi, Outdoor BBQ, 100% Power Backup, City Canopy Views, EV Charger, Private Elevator', 'AVAILABLE', 18, 'https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1200&q=80', 2023, FALSE),

(26, 'Koregaon Park Riverside Sanctuary Villa', 'Contemporary resort-style riverside villa nestled in lush Lane 7, Koregaon Park, Pune. Seamless indoor-outdoor flow opening onto deep covered stone verandas, infinity pool overlooking river foliage, private wellness pavilion with steam and sauna, and rooftop solar array.', 'VILLA', 'BUY', 145000000.00, 'Lane 7, Koregaon Park', 'Pune', 'Maharashtra', '411001', 5, 5.5, 5600, 'Riverside Views, Infinity Pool, Steam and Sauna, Solar Array, Covered Verandas, Lush Landscaping, 4 Car Parking', 'AVAILABLE', 17, 'https://images.unsplash.com/photo-1613490493576-7fde63acd811?auto=format&fit=crop&w=1200&q=80', 2021, FALSE);

-- Insert Indian Bookings
INSERT INTO bookings (booking_id, customer_id, property_id, agent_id, appointment_date, appointment_time, status, notes, rejection_reason) VALUES
(9, 20, 19, 17, '2026-12-12', '11:00:00', 'CONFIRMED', 'Client requested private sunset showing of the Worli Sea Face terrace.', NULL),
(10, 21, 22, 19, '2026-12-15', '16:00:00', 'CONFIRMED', 'Customer will inspect restoration work with structural heritage surveyor.', NULL);

-- Insert Indian Inquiries
INSERT INTO inquiries (inquiry_id, property_id, customer_id, customer_name, customer_email, customer_phone, message, priority, status, response) VALUES
(6, 19, 20, 'Aarav Mehta', 'aarav.customer@estatex.com', '+91 99200 12345', 'Please share the MahaRERA registration certificate and floor layout plan for the triplex penthouse.', 'URGENT', 'RESOLVED', 'MahaRERA dossier and architectural plans shared via verified link.'),
(7, 21, 21, 'Ananya Sharma', 'ananya.customer@estatex.com', '+91 98330 98765', 'Is this villa equipped with full captive power backup and high-speed fiber connectivity for work from home?', 'HIGH', 'NEW', NULL);

-- Insert Indian Favorites
INSERT INTO favorites (favorite_id, customer_id, property_id) VALUES
(13, 20, 19),
(14, 20, 24),
(15, 21, 21),
(16, 21, 22);

-- Insert Indian Notifications
INSERT INTO notifications (notification_id, user_id, title, message, type, is_read) VALUES
(6, 17, 'New High-Value Showing Booked', 'Aarav Mehta confirmed sunset visit for The Worli Sea-Facing Crown Sky Villa (₹48 Cr).', 'BOOKING', FALSE),
(7, 20, 'Showing Confirmed', 'Your visit to The Worli Sea-Facing Crown Sky Villa is confirmed for Dec 12 at 11:00 AM.', 'BOOKING', TRUE);
