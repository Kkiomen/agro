// Komunikat o sukcesie znika sam po 5 s (bledy zostaja, az klient je zamknie).
function dismissLater(alert) {
    if (!alert.classList.contains('alert-success') || alert.dataset.asToast) return;
    alert.dataset.asToast = '1';
    setTimeout(() => {
        alert.classList.add('is-leaving');
        setTimeout(() => alert.remove(), 220);
    }, 5000);
}

function init() {
    document.querySelectorAll('.sylius-messages .alert').forEach(dismissLater);
}

if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', init);
else init();
