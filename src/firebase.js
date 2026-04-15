import { initializeApp } from 'firebase/app';
import { getAuth, signInWithEmailAndPassword, createUserWithEmailAndPassword, signOut } from 'firebase/auth';

const firebaseConfig = {
  apiKey: "AIzaSyDemo_Key_Replace_With_Real_Key",
  authDomain: "incredible-karnataka.firebaseapp.com",
  projectId: "incredible-karnataka",
  storageBucket: "incredible-karnataka.appspot.com",
  messagingSenderId: "123456789",
  appId: "1:123456789:web:abcdef123456"
};

const app = initializeApp(firebaseConfig);
export const auth = getAuth(app);

// Mock users for demo (since Firebase needs real config)
const DEMO_USERS = [
  { email: 'superadmin@karnataka.app', password: 'superadmin123', name: 'Super Admin', role: 'superadmin' },
  { email: 'admin@karnataka.app', password: 'admin123', name: 'Admin User', role: 'admin' },
];

export const loginWithEmail = async (email, password) => {
  // Try Firebase first
  try {
    const userCredential = await signInWithEmailAndPassword(auth, email, password);
    return { success: true, user: userCredential.user };
  } catch (firebaseError) {
    // Fallback to demo users if Firebase not configured
    const demoUser = DEMO_USERS.find(u => u.email === email && u.password === password);
    if (demoUser) {
      return { success: true, user: demoUser };
    }
    return { success: false, error: 'Invalid email or password' };
  }
};

export const logout = async () => {
  try {
    await signOut(auth);
  } catch (e) {
    // Ignore Firebase logout errors
  }
};

export default app;
