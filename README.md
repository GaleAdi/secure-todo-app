# 📝 To-Do List Application (Flutter & Firebase)

A mobile To-Do List application built using **Flutter** and **Firebase** as part of a university project.  
This application implements full **CRUD (Create, Read, Update, Delete)** functionality and user authentication.

---

## 📌 Project Description

This application allows users to:
- Register and login using Firebase Authentication
- Create, read, update, and delete personal to-do tasks
- Manage tasks based on selected dates (calendar-based)
- View all tasks without switching dates
- Store data securely in Firebase Firestore
- Logout safely from the application

Each task is **separated per user**, ensuring data privacy.

---

## 🚀 Features

- 🔐 User Authentication (Login & Register)
- 🗂️ CRUD To-Do List
- 📆 Calendar-based task management
- 👤 Tasks separated per user
- ☁️ Firebase Firestore database
- 🎨 Modern UI/UX (Material Design)
- 🚪 Logout functionality

---

## 🛠️ Technologies Used

- **Flutter** (Dart)
- **Firebase Authentication**
- **Cloud Firestore**
- Android Studio
- Material UI

---

## 📂 Project Structure

lib/
├── auth/
│ ├── login_screen.dart
│ └── register_screen.dart
├── screens/
│ ├── home_screen.dart
│ ├── add_task_screen.dart
│ └── statistics_screen.dart
├── services/
│ ├── auth_service.dart
│ └── firestore_service.dart
└── main.dart

assets/
android/
pubspec.yaml

---

## ⚙️ Installation & Setup

### 1️⃣ Prerequisites
- Flutter SDK installed
- Android Studio
- Firebase project created

---

### 2️⃣ Clone / Extract Project
Extract the ZIP file or clone the repository.

---

### 3️⃣ Install Dependencies
bash
flutter pub get

---

### 4️⃣ Firebase Configuration

Make sure the following file exists:

android/app/google-services.json


Enable in Firebase Console:

Authentication (Email & Password)

Cloud Firestore

### 5️⃣ Run Application
flutter run

### 🗄️ Firestore Database Structure
tasks (collection)
└── autoId (document)
├── title: String
├── description: String
├── date: Timestamp
├── userId: String
├── isDone: Boolean

### 📱 Platform

✅ Android
❌ Web (not used)
❌ iOS (not configured)

### 👤 Developer

Name: Muhammad Gale Adi Saputra
Project Type: University Assignment
Framework: Flutter
Database: Firebase Firestore