# Fix Firestore Permission Denied for Migration

The goal is to resolve the `[cloud_firestore/permission-denied]` error encountered during the data migration process. This error occurs because the current Firestore security rules do not allow the application to write data to the collections.

## User Review Required

> [!IMPORTANT]
> The proposed security rules will allow **any authenticated user** to write to the portfolio collections. In a production environment, you should restrict this to specific admin UIDs.

## Proposed Changes

### Firebase Configuration

#### [NEW] [firestore.rules](file:///E:/iclones/portfolio_gnaro/firestore.rules)
Create a new file to define security rules that allow public reading and authenticated writing.

#### [MODIFY] [firebase.json](file:///E:/iclones/portfolio_gnaro/firebase.json)
Update `firebase.json` to include the `firestore` configuration pointing to the new rules file.

## Verification Plan

### Manual Verification
1. Deploy the new rules using the Firebase CLI: `firebase deploy --only firestore:rules`.
2. Restart the application.
3. Log in to the application (if you haven't already).
4. Click on "MIGRER LES DONNÉES INITIALES (Admin)" in the Login view.
5. Verify in the logs that the migration completes successfully.
