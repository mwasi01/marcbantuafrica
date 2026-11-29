(function () {
    'use strict';

    document.addEventListener('DOMContentLoaded', async () => {
        const link = document.getElementById('android-apk-download');
        const label = link?.querySelector('span');
        const status = document.getElementById('android-apk-status');
        const version = document.getElementById('android-apk-version');
        if (!link || !label || !status) return;

        try {
            const response = await window.Api.appDownloads();
            const app = response.ok ? response.data?.android : null;
            const url = typeof app?.url === 'string' ? app.url : '';
            let parsed;
            try { parsed = new URL(url); } catch { }
            if (!parsed || parsed.protocol !== 'https:' || !app?.available) {
                label.textContent = 'Android app download coming soon';
                status.textContent = 'The official APK is not published yet.';
                link.setAttribute('aria-disabled', 'true');
                return;
            }
            link.href = parsed.href;
            link.removeAttribute('aria-disabled');
            link.setAttribute('download', '');
            label.textContent = 'Download Android APK';
            status.textContent = 'Official Marcbantu Africa Android app.';
            if (version && app.version) version.textContent = `Version ${app.version}`;
        } catch (error) {
            label.textContent = 'Android app download unavailable';
            status.textContent = 'Could not load release information. Please try again later.';
            console.error('[download.js] release metadata request failed', error);
        }
    });
})();
