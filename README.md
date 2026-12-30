# Flutter Supabase Notes App

## App Showcase

![Flutter Supabase Notes App](note.png)
## Overview

A note-taking application built with Flutter and Supabase. It allows users to create, manage, and organize their personal notes with authentication, cloud database integration, and image uploads.

The project demonstrates practical backend integration, reactive state management, and a structured, maintainable codebase.

## Features

- User registration, login, and logout.
- Create, read, update, and delete notes (CRUD).
- Upload and manage note images.
- Cloud database integration.
- User-specific data access using Row Level Security (RLS).
- Reactive state management using BLoC.
- Responsive user interface.

## Technologies & Tools

| Technology | Purpose |
|---|---|
| Flutter & Dart | Application development |
| Supabase Auth | User authentication |
| PostgreSQL | Database management |
| Supabase Storage | Image storage |
| Flutter BLoC | State management |
| Flutter ScreenUtil | Responsive design |
| Git & GitHub | Version control |

## Project Architecture

The project follows a structured architecture with separation of responsibilities:

- **Data Layer:** Models and repositories.
- **Service Layer:** Supabase authentication and database operations.
- **Presentation Layer:** Screens, widgets, and BLoC state management.
- **Core Layer:** Application theme and shared resources.

## Getting Started

1. Clone the repository.
2. Run `flutter pub get`.
3. Configure your Supabase project, database, storage, and access policies.
4. Set your Supabase URL and publishable key in `lib/main.dart`.
5. Run `flutter run`.

## Developer

**Maysaa Mashal AlWakkaa**

Informatics Engineer | Flutter Developer

[GitHub Profile](https://github.com/maysaamashalalwaakkaa)
