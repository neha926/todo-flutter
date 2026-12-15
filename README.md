
# Full Stack Todo App

A full-stack Todo Application built using Flutter, Node.js, Express.js and MongoDB.

## Features

- User Registration and Login
- JWT Authentication
- Password Hashing using bcrypt
- Create, Read, Update and Delete Tasks
- Task Status: Pending, In Progress, Done
- Task Priority: Low, Medium, High
- Due Date Selection
- Search Tasks by Title
- Filter Tasks by Status
- Pull to Refresh
- Provider State Management
- Secure Token Storage
- MongoDB Database Integration

## Tech Stack

### Frontend
- Flutter
- Dart
- Provider
- HTTP
- Flutter Secure Storage

### Backend
- Node.js
- Express.js
- MongoDB
- Mongoose
- JWT
- bcryptjs

## Project Structure

todo_app/
- backend/
  - config/
  - middleware/
  - models/
  - routes/
  - server.js
- mobile/
  - lib/
    - providers/
    - services/
    - models/
    - main.dart
- README.md

## Backend Setup

1. Open the backend folder.

2. Install dependencies:

   npm install

3. Create a .env file:

   PORT=5000
   MONGO_URI=your_mongodb_connection_string
   JWT_SECRET=your_secret_key

4. Start the backend:

   node server.js

Backend runs at:

http://localhost:5000

## Flutter Setup

1. Open the mobile folder.

2. Install dependencies:

   flutter pub get

3. Run the application in Chrome for local preview:

   flutter run -d chrome

## API Endpoints

### Authentication

| Method | Endpoint | Description |
|---|---|---|
| POST | /auth/register | Register user |
| POST | /auth/login | Login user |

### Todo APIs

| Method | Endpoint | Description |
|---|---|---|
| GET | /todos | Get all todos |
| POST | /todos | Create todo |
| PUT | /todos/:id | Update todo |
| DELETE | /todos/:id | Delete todo |

Todo APIs require JWT authentication.

## Security

- Passwords are hashed using bcrypt.
- JWT is used for authentication.
- Environment variables store sensitive configuration.
- Users can access only their own tasks.

## Author

Developed as a Full Stack Todo App Internship Assignment.
