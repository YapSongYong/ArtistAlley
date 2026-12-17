# Artist Alley 🎨

**Artist Alley** is a Flutter-based mobile application designed to enhance the convention-going experience by bringing convention bookings, merchandise browsing, and attendee services into one convenient platform.

The application allows users to explore upcoming conventions, book their attendance, browse products offered by different vendor booths, and enjoy additional features that make attending conventions more convenient and organised.

## ✨ Key Features

### 1. Convention Booking
- Browse available conventions and their details.
- Explore convention information before attending.
- Book conventions directly through the application.
- Manage convention-related information.

### 2. Booth Catalogue and Shopping
- Browse items offered by different convention booths.
- View merchandise available at conventions.
- Add items to a shopping cart.
- Manage selected items before purchasing.

### 3. QR Code Entry and Security
- Generate QR codes for convention-related access.
- Allow QR codes to be used for attendee verification at convention entrances.
- Help improve entry management and provide an additional layer of security.

### 4. User Account and Personalisation
- Create and manage user profiles.
- Customise profile avatars.
- Access account settings.
- Personalise the application experience.

### 5. Additional Features
The application also includes several supporting features:

- **Bookmarks:** Save items or content for later.
- **Favourites:** Keep track of preferred items.
- **Shopping Cart:** Manage selected merchandise.
- **History:** Access previous activity.
- **Notifications:** Receive relevant updates.
- **Profile Management:** Manage personal account information.

## 🛠️ Technologies Used

| Technology | Purpose |
|---|---|
| Flutter | Mobile application development |
| Dart | Main programming language |
| Firebase | Backend and application services |
| QR Code | Convention entry verification |

## 📂 Project Structure

The project is organised into separate Dart files to manage different application pages and functionalities.

| File | Purpose |
|---|---|
| `main.dart` | Main application entry point |
| `HomePage.dart` | Main homepage |
| `ShopConvention.dart` | Convention browsing and shopping |
| `Catalogue.dart` | Merchandise catalogue |
| `CartPage.dart` | Shopping cart interface |
| `Cart_data.dart` | Shopping cart data management |
| `ArtistShop.dart` | Artist shop functionality |
| `SettingPage.dart` | Application settings |
| `accountpage.dart` | Account management |
| `profilepage.dart` | User profile |
| `avatars.dart` | Avatar-related functionality |
| `avatarselector.dart` | Avatar selection |
| `bookmarks.dart` | Bookmark functionality |
| `fav.dart` | Favourite items |
| `history.dart` | Activity history |
| `notification.dart` | Notifications |
| `qrcode.dart` | QR code functionality |
| `colorcode.dart` | Colour-related utilities |
| `common_widgets.dart` | Reusable UI components |
| `firebase_options.dart` | Firebase configuration |
| `testuser.dart` | User testing functionality |

## 🚀 Getting Started

### Prerequisites
- Flutter SDK
- Dart SDK
- Android Studio or Visual Studio Code
- Firebase project configuration

### Installation

1. Clone the repository:

   ```bash
   git clone <repository-url>
   ```

2. Navigate into the project directory:

   ```bash
   cd <project-folder>
   ```

3. Install the required dependencies:

   ```bash
   flutter pub get
   ```

4. Configure Firebase using your project's Firebase configuration.

5. Run the application:

   ```bash
   flutter run
   ```

## 🎯 Project Objective

The objective of Artist Alley is to provide a more convenient and integrated convention experience for attendees.

Instead of relying on separate platforms for convention bookings, merchandise discovery, and attendee management, Artist Alley brings these functions together in a single mobile application.

By incorporating QR code-based entry verification, shopping functionalities, and personalised user features, the application aims to make convention attendance more accessible, organised, and enjoyable.

---

**Project:** Artist Alley  
**Platform:** Mobile Application  
**Framework:** Flutter  
**Language:** Dart  
**Backend:** Firebase