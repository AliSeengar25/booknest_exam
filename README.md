# BookNest | Flutter Final Examination

**AshreiTech Academy · Section C · 30 marks**  
Instructor — Muhammad Taba Sualeh  
Development time — 130 minutes, followed by 5 minutes for packaging and submission

Build a Flutter app that lets a reader create an account, discover books and save favourites. Match the seven supplied Figma screens and use the live BookNest API. Submit one working project.

## FIGMA LINK
https://www.figma.com/design/ayKjEPakrgDyJNUCcKLfmL/BookNest-%E2%80%94-Discover-Your-Next-Read--Exam-Design-?node-id=0-1&t=gRa6lJD5zqmOTdZz-1

## Start here

1. Open the preconfigured `booknest_exam` project. Run `flutter pub get` and `flutter run` on your chosen device. The project supports Android, iOS and web.
2. **Figma design** — use the BookNest link shared by your instructor at the start of Section C.
3. Open the supplied `BookNest-API.md` for response examples. Import `BookNest.postman_collection.json` into Postman. Set your own local `name`, `email` and `password` values.
4. Create your own account using your slot and roll number, such as `evening.042@example.com`. Use an exam-only password. Keep your CNIC on the printed booklet only. Registration creates an account. You must then log in.

> Register each email only once. If you registered in Postman, use the same credentials to log in through the app. Use a different unique exam address to demonstrate Sign Up in the app.

## What to build

| Screen | Required behaviour |
|---|---|
| Splash | Show the logo, tagline and progress. Check the remembered session before choosing Home or Login. |
| Login | Include email, password visibility, Remember Me, Login and a Sign Up link. After successful login, clear the authentication screens from the back stack. |
| Sign Up | Collect name, email, password and confirmation. Check required values, email format, minimum six-character password and matching confirmation. On success, return to Login. |
| Home | Greet the user by name. Show search and a vertical `ListView.builder` of horizontal cards with cover, title, author, rating and save control. Include Home, Saved and Profile tabs. |
| Book Details | Pass the selected book directly. Show its cover, title, author, rating, genre, page count, description and save/remove action. |
| Saved Books | Load all saved books for this account. Reuse the book card. Allow opening Details and removing a book. |
| Profile | Display initials, name, email and total saved count. Log out, clear stored credentials and user-specific state, then prevent Back from reopening Home. |

### Session and loading behaviour

- With **Remember Me** checked, persist the flag and access token in SharedPreferences. On restart, call `GET /auth/me` before opening Home. Clear invalid credentials on 401. Offer Retry on connection or server failure.
- With Remember Me unchecked, clear any older saved session. Keep the current token in memory only. Restarting the app should open Login. Never save passwords.
- Show progress during requests, useful errors and distinct empty states for no search results and no saved books. Keep save icons, Saved Books and the profile count synchronized. A failed request must leave them consistent.

### Pagination and search

Load 10 books per page. Append the next page once when the user reaches the bottom. Show a bottom loader, preserve existing results on failure and stop when `hasNextPage` is false.

Wait **500 milliseconds after the last keystroke** before searching the API. Reset to page 1 for each new query. Keep the query when loading more pages. Clearing search restores the full catalog from page 1. Older responses must not replace newer results. Try `forest` to test multiple pages.

## API quick reference

**Base URL** — `https://booknest-exam-api.vercel.app/api`

Append each path below directly. The base URL already contains `/api`. Send JSON with `Content-Type: application/json`. For protected requests add `Authorization: Bearer <accessToken>`.

| Method | Path | Access | Input | Successful response |
|---|---|---|---|---|
| POST | `/auth/register` | Public | Name, email and password as `name`, `email`, `password` | 201 · `data.user` |
| POST | `/auth/login` | Public | `email`, `password` | 200 · `data.accessToken`, `data.user` |
| GET | `/auth/me` | Bearer | None | 200 · `data.user` |
| GET | `/books?page=1&limit=10&search=forest` | Bearer | Omit `search` to browse all books | 200 · `data.books`, `data.pagination` |
| GET | `/favorites` | Bearer | None | 200 · `data.books` |
| POST | `/favorites` | Bearer | `{"bookId":1}` | 201 · `data.isFavorite` is true |
| DELETE | `/favorites/:bookId` | Bearer | Replace `:bookId` with the integer ID. No body. | 200 · `data.isFavorite` is false |

Use the complete `coverImage` URL returned by the server. Read `success`, `message` and `data` from each response. Display the server message on failure. Common errors include 400 for invalid parameters, 401 for incorrect credentials or an expired token, 404 for a missing record, 409 for a duplicate and 422 for invalid fields.

## Technical requirements and exam rules

- Follow MVC. Separate models, views, controllers, services, constants and reusable widgets. Use named `fromJson` constructors, a shared HTTP service and a storage service.
- Create separate static classes for `AppAssets`, `AppColors` and `ApiEndpoints` in `app_assets.dart`, `app_colors.dart` and `api_endpoints.dart`.
- Use GetX for state, dependencies and direct navigation. Use reactive values and `Obx` or `GetBuilder` as appropriate. **No `setState()` or named routes.**
- Check inputs directly in controllers or button handlers. Do not use `Form`, `GlobalKey` or form validators.
- Approved packages are `get`, `http`, `shared_preferences` and optional `google_fonts`. Implement pagination and debounce yourself.
- Use only the supplied resources, standard IDE tools and official Flutter, Dart, GetX and approved package documentation. Disable AI completion.
- You may reuse only your own previously written presentation-only custom widgets. No AI assistance, web searches, tutorials, messaging, classmates’ code, Figma code export or copied functionality from any repository, including your own.

## Marking scheme

| Assessment | Marks |
|---|---:|
| MVC, static classes, models, services and reusable widgets | 3 |
| Figma accuracy and consistency across seven screens | 5 |
| Splash, Remember Me and token validation | 3 |
| Sign Up, Login and direct input checks | 4 |
| Home API integration and dynamic list | 2 |
| Pagination | 2 |
| Debounced server search | 2 |
| Book Details and data passing | 1 |
| Saved books, persistence and synchronization | 3 |
| Profile and logout | 1 |
| GetX state and direct navigation | 3 |
| Loading, error and empty states | 1 |
| **Total** | **30** |

## Before submitting

- [ ] Test Sign Up, Login and a full restart with Remember Me both checked and unchecked.
- [ ] Search, load a second page, clear search and verify the list resets.
- [ ] Save a book, reopen the app and remove it from Saved. Check the profile count and Home icon.
- [ ] Log out and confirm Back cannot reopen Home.
- [ ] Submit `RollNo_Name_C.zip` with the runnable project, platform folders, assets, `lib/`, `pubspec.yaml` and `pubspec.lock`. Exclude `build/`, `.dart_tool/`, `.git/`, credentials and personal Postman exports.
- [ ] Return Booklet 3 with your name, roll number, CNIC and slot completed.
