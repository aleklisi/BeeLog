let waitingWorker = null;
let reloadingForUpdate = false;

function scheduleIdle(callback) {
    if (typeof window.requestIdleCallback === 'function') {
        window.requestIdleCallback(callback, { timeout: 3000 });
    } else {
        window.setTimeout(callback, 1500);
    }
}

export function registerPwa(app) {
    const emitOnlineStatus = () => {
        const isOnline = typeof navigator !== 'undefined' ? navigator.onLine !== false : true;
        app.ports.onlineStatusChanged?.send(!isOnline);
    };

    emitOnlineStatus();
    window.addEventListener('online', emitOnlineStatus);
    window.addEventListener('offline', emitOnlineStatus);

    const notifyUpdate = (worker) => {
        if (!worker) return;
        waitingWorker = worker;
        app.ports.swUpdateAvailable?.send(null);
    };

    app.ports.jsApplySwUpdate?.subscribe(() => {
        if (waitingWorker) {
            waitingWorker.postMessage({ type: 'SKIP_WAITING' });
        } else {
            window.location.reload();
        }
    });

    if (typeof navigator === 'undefined' || !('serviceWorker' in navigator)) return;
    if (import.meta.env?.DEV) return;

    navigator.serviceWorker.addEventListener('controllerchange', () => {
        if (reloadingForUpdate) return;
        reloadingForUpdate = true;
        window.location.reload();
    });

    scheduleIdle(() => {
        navigator.serviceWorker
            .register('/sw.js', { scope: '/' })
            .then((registration) => {
                if (registration.waiting && navigator.serviceWorker.controller) {
                    notifyUpdate(registration.waiting);
                }
                registration.addEventListener('updatefound', () => {
                    const installing = registration.installing;
                    if (!installing) return;
                    installing.addEventListener('statechange', () => {
                        if (installing.state === 'installed' && navigator.serviceWorker.controller) {
                            notifyUpdate(installing);
                        }
                    });
                });
            })
            .catch((error) => {
                console.warn('BeeLog SW registration failed:', error?.message || error);
            });
    });
}
