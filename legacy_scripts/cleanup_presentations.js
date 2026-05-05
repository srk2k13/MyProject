/**
 * AgentMitra Firestore Cleanup Script
 * 
 * This script removes old/dummy presentations from your Firestore database,
 * leaving only the new professional LIC-branded templates.
 * 
 * Instructions:
 * 1. Ensure you have Node.js installed.
 * 2. Run: npm install firebase-admin
 * 3. Run: node cleanup_presentations.js
 */

const admin = require('firebase-admin');

// Initialize with your project ID
admin.initializeApp({
  projectId: 'agentmitra-c7415'
});

const db = admin.firestore();

async function cleanup() {
  console.log('--- Starting Firestore Cleanup ---');
  
  const presRef = db.collection('presentations');
  
  // 1. Find all festival/plan presentations that are NOT using the new standard IDs
  // We keep: Canva AI, lic_umang_945, lic_lakshya_933, lic_moneyback_932,
  // and those ending in _01 (the new festival ones).
  
  const snapshot = await presRef.get();
  let deletedCount = 0;
  
  const validIds = [
    'lic_umang_945', 
    'lic_lakshya_933', 
    'lic_moneyback_932',
    'EAHEw8E8tzU' // Canva Template
  ];

  for (const doc of snapshot.docs) {
    const data = doc.data();
    const templateId = data.templateId || '';
    
    // Logic: If it's NOT a valid ID AND NOT a Canva-generated one AND NOT a new festival one (_01)
    const isNewFestival = templateId.endsWith('_01');
    const isCanvaGenerated = templateId.startsWith('canva-');
    const isValid = validIds.includes(templateId) || isNewFestival || isCanvaGenerated;

    if (!isValid) {
      console.log(`Deleting old presentation: ${doc.id} (Template: ${templateId})`);
      await doc.ref.delete();
      deletedCount++;
    }
  }

  console.log(`--- Cleanup Finished! Deleted ${deletedCount} old items. ---`);
  process.exit(0);
}

cleanup().catch(err => {
  console.error('Error during cleanup:', err);
  process.exit(1);
});
