# MessSystem – Smart College Mess Management System

MessSystem is a web-based college mess management application that allows students to explore food menus, book meals, select pickup slots, and manage their bookings. It also provides an admin dashboard to manage food items, meal slots, and student bookings.

## Features

### Student
- Student registration and login.
- Browse food items with prices and images.
- View vegetarian and non-vegetarian options.
- Select available meal pickup slots.
- Book meals using different payment methods.
- View booking details.

### Admin
- Separate admin login.
- Admin dashboard.
- Add and manage food menu items.
- Upload food images.
- Add, edit, and delete meal slots.
- View and update booking statuses.

## Technologies Used

- **Frontend:** HTML, CSS, JavaScript, JSP
- **Backend:** Java Servlets
- **Database:** MySQL
- **Server:** GlassFish
- **IDE:** NetBeans
- **Local Environment:** XAMPP

## Database Setup

1. Start Apache and MySQL in XAMPP.
2. Open phpMyAdmin.
3. Create a database named `mess_system`.
4. Import the provided `mess_system_schema.sql` file.
5. Configure the database connection in `DBConnection.java` according to your local MySQL settings.

**Note:** Do not use real passwords or private student data in the public repository.

## How to Run the Project

1. Install JDK, NetBeans, GlassFish, and XAMPP.
2. Clone or download this repository.
3. Open the project in NetBeans.
4. Start MySQL using XAMPP.
5. Set up the database using the instructions above.
6. Configure the database connection.
7. Run the project on GlassFish.

## Image Upload Configuration

The application uses `C:/MessSystemUploads` to store uploaded food images.

Create this folder on your computer and ensure the GlassFish server has permission to access it.

## Project Purpose

This project was developed as an academic project to simplify college mess operations through online meal booking and centralized administration.

---

**Developed as a student project.**