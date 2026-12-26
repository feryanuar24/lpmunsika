import { initializeApp } from "firebase/app";
import { getMessaging, getToken, isSupported, onMessage } from "firebase/messaging";

const firebaseConfig = {
    apiKey: import.meta.env.VITE_FIREBASE_API_KEY,
    authDomain: import.meta.env.VITE_FIREBASE_AUTH_DOMAIN,
    projectId: import.meta.env.VITE_FIREBASE_PROJECT_ID,
    storageBucket: import.meta.env.VITE_FIREBASE_STORAGE_BUCKET,
    messagingSenderId: import.meta.env.VITE_FIREBASE_MESSAGING_SENDER_ID,
    appId: import.meta.env.VITE_FIREBASE_APP_ID,
    measurementId: import.meta.env.VITE_FIREBASE_MEASUREMENT_ID,
};

let messagingPromise = null;

function isAuthenticated() {
    return document.querySelector('meta[name="auth_user"]')?.content === "1";
}

function hasFirebaseConfig() {
    return Boolean(
        firebaseConfig.apiKey &&
            firebaseConfig.projectId &&
            firebaseConfig.messagingSenderId &&
            firebaseConfig.appId,
    );
}

async function getMessagingInstance() {
    if (messagingPromise) {
        return messagingPromise;
    }

    messagingPromise = (async () => {
        try {
            if (
                !hasFirebaseConfig() ||
                !window.isSecureContext ||
                !("Notification" in window)
            ) {
                return null;
            }

            const supported = await isSupported();
            if (!supported) {
                return null;
            }

            const app = initializeApp(firebaseConfig);
            return getMessaging(app);
        } catch {
            return null;
        }
    })();

    return messagingPromise;
}

// Notification permission and token retrieval
export async function initFCM() {
    try {
        const vapidKey = import.meta.env.VITE_FIREBASE_VAPID_KEY;
        if (!isAuthenticated() || !vapidKey) {
            return;
        }

        const messaging = await getMessagingInstance();
        if (!messaging) {
            return;
        }

        if (Notification.permission === "denied") {
            return;
        }

        const permission =
            Notification.permission === "granted"
                ? "granted"
                : await Notification.requestPermission();

        if (permission !== "granted") {
            return;
        }

        const fcmToken = await getToken(messaging, { vapidKey });
        const csrfToken = document.querySelector(
            'meta[name="csrf_token"]',
        )?.content;

        if (!fcmToken || !csrfToken) {
            return;
        }

        const response = await fetch("/users/save-fcm-token", {
            method: "POST",
            headers: {
                "Content-Type": "application/json",
                Accept: "application/json",
                "X-CSRF-TOKEN": csrfToken,
            },
            body: JSON.stringify({ fcm_token: fcmToken }),
        });

        if (
            !response.ok ||
            !response.headers.get("content-type")?.includes("application/json")
        ) {
            return;
        }

        await response.json();
    } catch {
        // Silently skip FCM errors when unsupported or blocked by browser settings.
    }
}

// Handle foreground messages
export async function listenFCM() {
    try {
        if (!isAuthenticated()) {
            return;
        }

        const messaging = await getMessagingInstance();
        if (!messaging) {
            return;
        }

        onMessage(messaging, (payload) => {
            if (Notification.permission !== "granted") {
                return;
            }

            new Notification(
                payload.data?.title || payload.notification?.title,
                {
                    body: payload.data?.body || payload.notification?.body,
                    icon: payload.data?.image || payload.notification?.image,
                },
            );
        });
    } catch {
        // Silently skip FCM listener errors.
    }
}
