/**
 * Marcbantu Africa — SW registration with forced update checking.
 */
if ('serviceWorker' in navigator) {
    window.addEventListener('load', async () => {
        try {
            const reg = await navigator.serviceWorker.register('/sw.js', {
                scope: '/',
                updateViaCache: 'none'
            });
            console.log('[SW] registered', reg.scope);

            reg.update();

            let refreshed = false;
            navigator.serviceWorker.addEventListener('controllerchange', () => {
                if (refreshed) return;
                refreshed = true;
                console.log('[SW] new controller — reloading');
                window.location.reload();
            });

            reg.addEventListener('updatefound', () => {
                const nw = reg.installing;
                if (!nw) return;
                nw.addEventListener('statechange', () => {
                    if (nw.state === 'installed' && navigator.serviceWorker.controller) {
                        nw.postMessage({ type: 'SKIP_WAITING' });
                    }
                });
            });
        } catch (err) {
            console.warn('[SW] registration failed', err);
        }
    });
}
