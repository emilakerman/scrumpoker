# How to build and deploy the app

1. Run `flutter build web --release`.
2. Log in to Firebase by running `firebase login`.
3. Choose the project you want to deploy to by running `firebase use [project-id]`.
4. Deploy the application by running `firebase deploy --only hosting`.
