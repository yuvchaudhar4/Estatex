# ESTATEX — Smart Real Estate Management System
### Complete Enterprise-Grade Java Full-Stack Web Application

[![Java Version](https://img.shields.io/badge/Java-17%2B%20%2F%2024-orange.svg)](https://www.oracle.com/java/)
[![Tomcat](https://img.shields.io/badge/Apache%20Tomcat-10.1%2B-blue.svg)](https://tomcat.apache.org/)
[![Jakarta EE](https://img.shields.io/badge/Jakarta%20Servlet-6.0-green.svg)](https://jakarta.ee/)
[![Database](https://img.shields.io/badge/MySQL-8.0%2B-blue.svg)](https://www.mysql.com/)
[![Architecture](https://img.shields.io/badge/Architecture-MVC%20%2B%20DAO%20%2B%20Service-purple.svg)]()
[![Build](https://img.shields.io/badge/Maven-3.6%2B-red.svg)](https://maven.apache.org/)

---

## 1. Project Introduction

**EstateX** is a complete, production-quality Java full-stack real estate web application engineered to commercial SaaS standards. The platform allows property buyers and renters to discover luxury architectural residences, schedule concurrency-safe walkthrough visits, receive algorithmic property recommendations, and conduct simulated escrow-backed deal closings.

This application is built from first principles demonstrating Core Java, Object-Oriented Programming (OOP), Collections & Generics, Multithreading & Synchronization, JDBC database connectivity, and Jakarta Servlets/JSP without relying on high-level abstraction frameworks like Spring Boot or Hibernate.

---

## 2. Technology Stack

### Backend:
- **Language:** Java 17+ (Compiled and verified on Java 24)
- **Web Tier:** Jakarta Servlet 6.0 (`jakarta.servlet.*`), JSP 3.1, JSTL 3.0
- **Server:** Apache Tomcat 10.1+ (Embedded runner + Standalone WAR packaging)
- **Persistence:** Pure JDBC (Java Database Connectivity) with `PreparedStatement`, `DriverManager`, and explicit transaction management (`commit()`, `rollback()`)
- **Database:** MySQL 8.0+ (Normalized schema with foreign key integrity)
- **Security:** BCrypt password hashing (`jBCrypt 0.4`), Anti-CSRF token verification, and Role-Based Access Control (RBAC)
- **Build System:** Apache Maven 3.6+ / Maven Wrapper (`mvnw`)
- **Testing:** JUnit 5 (Unit and integration concurrency tests) with H2 test isolation

### Frontend:
- **HTML5 & CSS3** with custom Design System inspired by Stripe and Linear
- **Typography:** Inter & Plus Jakarta Sans via Google Fonts
- **Styling:** Bootstrap 5.3 + Custom CSS variables (`assets/css/style.css`)
- **Icons:** Font Awesome 6.5
- **Interactive Visualizations:** Chart.js 4.4 (Live analytics line, doughnut, bar, and pie charts)
- **Client Logic:** Vanilla JavaScript (`assets/js/main.js` and `assets/js/charts.js`)

---

## 3. Demonstration Credentials

The application is pre-seeded with realistic demonstration accounts. The login page also includes **One-Click Quick-Fill buttons** for effortless evaluation:

| Role | Email | Password | Access Level |
| :--- | :--- | :--- | :--- |
| **Administrator** | `admin@estatex.com` | `password123` | Full system access, analytics, user management, reports |
| **Real Estate Agent** | `sarah.agent@estatex.com` | `password123` | Add/edit properties, manage inquiries, approve tour appointments |
| **Customer / Buyer** | `alex.customer@estatex.com` | `password123` | Browse catalog, book walkthrough visits, save favorites, submit inquiries |

*Note: Passwords in database are hashed with BCrypt. Pre-seeded alternative agent accounts include `david.agent@estatex.com`, `elena.agent@estatex.com`, etc.*

---

## 4. Key Architectural Highlights & Rubric Compliance

1. **Four OOP Pillars:**
   - **Encapsulation:** Model classes with private fields and getters/setters (`User`, `Property`, `Booking`, `Transaction`, `Inquiry`, `Favorite`, `Notification`).
   - **Inheritance:** Class hierarchy `User` (abstract) $\to$ `Admin`, `Agent`, `Customer`.
   - **Polymorphism:** Method overriding (`getDashboardRedirectUrl()`, `canPerformAction()`, `getDisplayBadge()`) and runtime dynamic dispatch.
   - **Abstraction:** Interfaces `Repository<T, ID>`, `PropertyOperations`, `BookingOperations`, `PaymentOperations`, `ReportGenerator`.
2. **Collections & Generics:**
   - `ArrayList` for dynamic property query results.
   - `HashMap` for user indexing and session mappings.
   - `HashSet` for $O(1)$ customer favorite IDs lookup.
   - `PriorityQueue<Inquiry>` for triaging customer inquiries by urgency (`URGENT` $\to$ `HIGH` $\to$ `MEDIUM` $\to$ `LOW`).
   - `Comparator<Property>` for multi-criteria sorting (Price ascending/descending, area sqft, creation date, match score).
   - Generic repository interface `Repository<T, ID>` implemented by all DAOs.
   - Generic utility class `CollectionUtils` with `Predicate<T>` and `Function<T, R>`.
3. **Multithreading & Synchronization:**
   - `NotificationThread extends Thread`: Asynchronous background notification dispatching without blocking web request threads.
   - `ReportGenerationThread implements Runnable`: Background analytical report and CSV compilation.
   - `PropertyImageProcessingThread implements Runnable`: Background image validation and metadata extraction.
   - `BookingProcessor`: Thread-safe appointment scheduling using synchronized blocks on fine-grained slot monitor locks, preventing double-booking race conditions.
4. **JDBC Connectivity:**
   - Thread-safe `DBConnection` singleton with connection management.
   - 100% `PreparedStatement` parameter binding to prevent SQL injection.
   - Multi-step ACID transactions with `setAutoCommit(false)`, `commit()`, and `rollback()` inside catch blocks.
5. **Innovation Features:**
   - **Smart Property Matching:** Multi-factor scoring algorithm matching customer budget, location, and bedroom preferences.
   - **Property Comparison:** Side-by-side comparison matrix of up to 4 listings across specs, pricing, sqft, and amenities.
   - **Live Market Insights:** Calculation of price per square foot, average metro pricing, and inventory ratios.
   - **Printable Reports & CSV Exports:** Instant streaming of 5 raw CSV reports.

---

## 5. Quick Start & Execution Guide

### Option A: 1-Click Embedded Execution (Zero Setup)
EstateX contains an embedded Apache Tomcat 10.1 bootstrap class (`com.estatex.server.EstateXServer`). You can compile and run the application instantly from the terminal:

```bash
# 1. Clone or navigate to the project directory
cd estatex

# 2. Compile and launch embedded Tomcat 10.1 server
.\mvnw.cmd exec:java
```

Once the console displays `EstateX Application running successfully!`, open your browser to:
**http://localhost:8080**

### Option B: Standalone WAR Deployment to Apache Tomcat 10.1+
```bash
# 1. Package the WAR file
.\mvnw.cmd clean package

# 2. Deploy target/estatex.war to Tomcat:
# Copy 'target/estatex.war' into your Tomcat 10.1+ 'webapps/' directory
# Start Tomcat: bin/startup.bat (Windows) or bin/startup.sh (Linux/macOS)
```
Access at: **http://localhost:8080/estatex**

---

## 6. MySQL Database Setup

1. Start your local MySQL 8.0+ server.
2. Open MySQL CLI or MySQL Workbench:
```sql
SOURCE c:/Users/Yuv Chaudhary/OneDrive/Desktop/estatex/database/estatex_db.sql;
```
3. Update `src/main/resources/application.properties` with your MySQL credentials:
```properties
db.url=jdbc:mysql://localhost:3306/estatex_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC&characterEncoding=UTF-8
db.username=root
db.password=your_mysql_password
```
*(Alternatively, configure environment variables `DB_URL`, `DB_USER`, `DB_PASSWORD`)*

---

## 7. Running Automated Test Cases

The test suite runs against an isolated in-memory test database using JUnit 5:

```bash
.\mvnw.cmd test
```

### Verified Test Suites:
- `UserAuthTest`: Tests registration, BCrypt verification, duplicate email rejection, and polymorphic RBAC permissions.
- `PropertyServiceTest`: Tests property creation, dynamic search/filter, Smart Matching algorithm, and comparison.
- `BookingConcurrencyTest`: Tests concurrent appointment booking and validates that synchronized locking prevents race conditions.
- `TransactionServiceTest`: Tests JDBC transactions, property status updates to `SOLD`, and revenue calculations.
- `CollectionsGenericsTest`: Tests `ArrayList`, `HashMap`, `HashSet`, `PriorityQueue`, `Comparator`, and generic utilities.

---

## 8. Project Structure

```
estatex/
|-- pom.xml                                   # Maven configuration with Tomcat 10 & Jakarta EE 10
|-- README.md                                 # Main project documentation
|-- database/
|   |-- estatex_db.sql                        # Normalized MySQL schema & realistic seed data
|-- src/
|   |-- main/
|   |   |-- java/com/estatex/
|   |   |   |-- database/DBConnection.java    # JDBC Singleton connection manager
|   |   |   |-- model/                        # Encapsulated models (User, Property, Booking, etc.)
|   |   |   |-- dao/                          # JDBC DAOs with PreparedStatement CRUD
|   |   |   |-- service/                      # Business logic, Collections, Matching Algorithm
|   |   |   |-- servlet/                      # Jakarta Servlets (Auth, Property, Booking, etc.)
|   |   |   |-- filter/                       # EncodingFilter, AuthenticationFilter, CsrfFilter
|   |   |   |-- interfaces/                   # Abstractions (Repository, PropertyOperations, etc.)
|   |   |   |-- exception/                    # Custom domain exception hierarchy
|   |   |   |-- threads/                      # Multithreading & BookingProcessor synchronization
|   |   |   |-- util/                         # CollectionUtils & PropertyComparators
|   |   |   |-- server/EstateXServer.java     # Embedded Tomcat 10 launcher
|   |   |-- resources/
|   |   |   |-- application.properties        # Database & application properties
|   |   |-- webapp/
|   |       |-- index.jsp                     # Hero Landing Page
|   |       |-- assets/                       # CSS, JavaScript, and Chart.js integration
|   |       |-- WEB-INF/
|   |           |-- web.xml                   # Jakarta EE 6.0 deployment descriptor
|   |           |-- views/                    # Protected MVC JSP templates
|   |-- test/java/com/estatex/                # JUnit 5 automated test suite
|-- docs/                                     # Comprehensive academic reports & guides
    |-- PROJECT_REPORT.md
    |-- ARCHITECTURE.md
    |-- DATABASE_DESIGN.md
    |-- TEST_CASES.md
    |-- JAVA_CONCEPTS.md
    |-- VIVA_QUESTIONS.md
```
