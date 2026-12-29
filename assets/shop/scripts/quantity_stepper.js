// Przyciski -/+ przy polu ilosci (strona produktu). Wysyla zdarzenia input/change, zeby komponent live widzial zmiane.
document.addEventListener('click', (event) => {
    const button = event.target.closest('[data-as-qty-step]');
    if (!button) {
        return;
    }

    const input = button.closest('[data-as-qty]')?.querySelector('input');
    if (!input) {
        return;
    }

    const min = Number(input.min || 1);
    const next = Math.max(min, (Number(input.value) || min) + Number(button.dataset.asQtyStep));
    input.value = String(next);
    input.dispatchEvent(new Event('input', { bubbles: true }));
    input.dispatchEvent(new Event('change', { bubbles: true }));
});
