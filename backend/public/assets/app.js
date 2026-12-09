(function () {
    'use strict';

    const root = document.documentElement;
    const themeToggles = document.querySelectorAll('[data-theme-toggle]');
    const themeMedia = window.matchMedia('(prefers-color-scheme: dark)');

    function temaAktif() {
        return root.dataset.theme === 'dark' ? 'dark' : 'light';
    }

    function perbaruiTombolTema() {
        const gelap = temaAktif() === 'dark';
        themeToggles.forEach(function (tombol) {
            tombol.setAttribute('aria-pressed', gelap ? 'true' : 'false');
            tombol.setAttribute('aria-label', gelap ? 'Aktifkan tema terang' : 'Aktifkan tema gelap');
            tombol.title = gelap ? 'Tema terang' : 'Tema gelap';
        });
    }

    themeToggles.forEach(function (tombol) {
        tombol.addEventListener('click', function () {
            const baru = temaAktif() === 'dark' ? 'light' : 'dark';
            root.dataset.theme = baru;
            try {
                localStorage.setItem('s3papd-theme', baru);
            } catch (e) {}
            perbaruiTombolTema();
        });
    });

    perbaruiTombolTema();

    if (themeMedia.addEventListener && !localStorage.getItem('s3papd-theme')) {
        themeMedia.addEventListener('change', function (event) {
            root.dataset.theme = event.matches ? 'dark' : 'light';
            perbaruiTombolTema();
        });
    }

    // Konfirmasi tindakan merusak tanpa alert() bawaan browser.
    const dialog = document.getElementById('confirm-dialog');
    const dialogMessage = document.getElementById('confirm-message');
    const dialogAccept = document.getElementById('confirm-accept');
    let formMenunggu = null;

    document.addEventListener('submit', function (event) {
        const form = event.target;
        if (!(form instanceof HTMLFormElement)) return;

        if (form.dataset.confirm && form.dataset.confirmed !== '1') {
            event.preventDefault();
            formMenunggu = form;
            if (dialog && typeof dialog.showModal === 'function') {
                dialogMessage.textContent = form.dataset.confirm;
                dialogAccept.textContent = form.dataset.confirmLabel || 'Ya, lanjutkan';
                dialog.showModal();
            } else if (window.confirm(form.dataset.confirm)) {
                form.dataset.confirmed = '1';
                form.requestSubmit();
            }
            return;
        }

        if (form.dataset.submitting === '1') {
            event.preventDefault();
            return;
        }

        form.dataset.submitting = '1';
        form.querySelectorAll('button[type="submit"], input[type="submit"]').forEach(function (tombol) {
            tombol.disabled = true;
            tombol.classList.add('is-loading');
        });
    });

    if (dialog) {
        dialog.addEventListener('close', function () {
            if (dialog.returnValue !== 'confirm' || !formMenunggu) {
                formMenunggu = null;
                return;
            }
            const form = formMenunggu;
            formMenunggu = null;
            form.dataset.confirmed = '1';
            form.requestSubmit();
        });
    }

    // Tampilkan/sembunyikan password.
    document.querySelectorAll('[data-password-toggle]').forEach(function (tombol) {
        tombol.addEventListener('click', function () {
            const input = document.getElementById(tombol.dataset.passwordToggle);
            if (!input) return;
            const terlihat = input.type === 'text';
            input.type = terlihat ? 'password' : 'text';
            tombol.setAttribute('aria-pressed', terlihat ? 'false' : 'true');
            tombol.setAttribute('aria-label', terlihat ? 'Tampilkan password' : 'Sembunyikan password');
            tombol.innerHTML = terlihat
                ? '<svg class="icon" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M2 12s3-7 10-7 10 7 10 7-3 7-10 7-10-7-10-7Z"/><circle cx="12" cy="12" r="3"/></svg>'
                : '<svg class="icon" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m2 2 20 20"/><path d="M6.71 6.71A10.5 10.5 0 0 0 2 12s3 7 10 7a10.5 10.5 0 0 0 5.29-1.71"/><path d="M10.58 10.58a2 2 0 0 0 2.83 2.83"/><path d="M16.1 16.1A10.5 10.5 0 0 0 22 12s-3-7-10-7a10.4 10.4 0 0 0-2.53.31"/></svg>';
        });
    });

    // Hitung karakter untuk field panjang.
    document.querySelectorAll('[data-counter]').forEach(function (field) {
        const target = document.getElementById(field.dataset.counter);
        const maks = field.getAttribute('maxlength');
        if (!target) return;
        const perbarui = function () {
            target.textContent = maks
                ? field.value.length + ' / ' + maks + ' karakter'
                : field.value.length + ' karakter';
        };
        field.addEventListener('input', perbarui);
        perbarui();
    });

    // Toast dari flash session.
    document.querySelectorAll('[data-toast]').forEach(function (toast) {
        const tutup = function () {
            toast.style.opacity = '0';
            toast.style.transition = 'opacity .18s ease-out';
            window.setTimeout(function () { toast.remove(); }, 200);
        };
        const tombol = toast.querySelector('[data-toast-close]');
        if (tombol) tombol.addEventListener('click', tutup);
        window.setTimeout(tutup, 5500);
    });

    // Fokuskan ringkasan galat setelah submit gagal.
    const errorSummary = document.getElementById('error-summary');
    if (errorSummary) {
        window.setTimeout(function () { errorSummary.focus(); }, 120);
    }
})();