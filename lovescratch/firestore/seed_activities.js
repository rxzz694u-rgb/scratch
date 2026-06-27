/**
 * seed_activities.js
 *
 * One-time script to push firestore/seed_activities.json into your
 * Firestore "activities" collection using the Firebase Admin SDK.
 *
 * Setup:
 *   1. npm install firebase-admin
 *   2. Download a service account key from:
 *      Firebase Console > Project Settings > Service Accounts >
 *      Generate new private key
 *      Save it as serviceAccountKey.json in this same folder.
 *   3. node seed_activities.js
 */

const admin = require('firebase-admin');
const fs = require('fs');
const path = require('path');

const serviceAccount = require('./serviceAccountKey.json');

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
});

const db = admin.firestore();

async function seed() {
  const filePath = path.join(__dirname, 'seed_activities.json');
  const activities = JSON.parse(fs.readFileSync(filePath, 'utf8'));

  const batch = db.batch();
  for (const activity of activities) {
    const ref = db.collection('activities').doc();
    batch.set(ref, activity);
  }

  await batch.commit();
  console.log(`Seeded ${activities.length} activities into Firestore.`);
}

seed().catch((err) => {
  console.error('Seeding failed:', err);
  process.exit(1);
});
