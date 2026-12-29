// Informacja zwrotna po kliknieciu "Dodaj do koszyka" na karcie: blokada przycisku + spinner (bez podwojnych klikniec).
document.addEventListener('submit', (event) => {
    const form = event.target;
    if (!(form instanceof HTMLFormElement) || !form.closest('.as-card__foot')) {
        return;
    }

    const button = form.querySelector('.as-card__cart');
    if (button) {
        button.disabled = true;
        button.classList.add('is-loading');
        button.setAttribute('aria-busy', 'true');
    }
});
