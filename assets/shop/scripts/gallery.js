// Galeria towaru: strzalki i miniatury na stronie oraz podglad na caly ekran (<dialog>).
// Przesuwanie palcem daje przegladarka (scroll-snap), tu tylko synchronizujemy stan.
const icon = (d) => `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="${d}"/></svg>`;
const behavior = () => (window.matchMedia('(prefers-reduced-motion: reduce)').matches ? 'instant' : 'smooth');

const trackOf = (root) => root.querySelector('[data-as-gallery-track]');
const indexOf = (track) => (track?.clientWidth ? Math.round(track.scrollLeft / track.clientWidth) : 0);

function goTo(root, index, how = behavior()) {
    const track = trackOf(root);
    if (!track) return;
    const target = Math.max(0, Math.min(track.children.length - 1, index));
    track.scrollTo({ left: target * track.clientWidth, behavior: how });
}

function sync(root) {
    const track = trackOf(root);
    if (!track?.clientWidth) return;
    const index = indexOf(track);
    if (root.dataset.asIndex === String(index)) return;
    root.dataset.asIndex = String(index);

    const current = root.querySelector('[data-as-gallery-current]');
    if (current) current.textContent = String(index + 1);
    root.querySelectorAll('[data-as-gallery-step]').forEach((button) => {
        button.disabled = Number(button.dataset.asGalleryStep) < 0 ? index === 0 : index === track.children.length - 1;
    });
    root.querySelectorAll('[data-as-gallery-go]').forEach((thumb) => {
        const active = Number(thumb.dataset.asGalleryGo) === index;
        thumb.classList.toggle('is-active', active);
        if (active) {
            thumb.setAttribute('aria-current', 'true');
            // Przewijamy sam pasek miniatur, nie strone.
            const strip = thumb.closest('[data-as-gallery-thumbs]');
            const item = thumb.parentElement;
            strip?.scrollTo({ left: item.offsetLeft - (strip.clientWidth - item.clientWidth) / 2, behavior: behavior() });
        } else {
            thumb.removeAttribute('aria-current');
        }
    });
}

function openPreview(source, links, start) {
    const many = links.length > 1;
    const dialog = document.createElement('dialog');
    dialog.className = 'as-preview';
    dialog.setAttribute('aria-label', 'Podgląd zdjęć');
    dialog.innerHTML = `
        <ul class="as-preview__track" data-as-gallery-track></ul>
        ${many ? `<button type="button" class="as-gal__nav as-gal__nav--prev" data-as-gallery-step="-1" aria-label="Poprzednie zdjęcie">${icon('M15 6l-6 6l6 6')}</button>
        <button type="button" class="as-gal__nav as-gal__nav--next" data-as-gallery-step="1" aria-label="Następne zdjęcie">${icon('M9 6l6 6l-6 6')}</button>
        <span class="as-gal__count" aria-live="polite"><span class="visually-hidden">Zdjęcie </span><span data-as-gallery-current></span> / ${links.length}</span>` : ''}
        <button type="button" class="as-preview__close" data-as-preview-close aria-label="Zamknij podgląd">${icon('M18 6L6 18M6 6l12 12')}</button>`;

    const track = trackOf(dialog);
    links.forEach((link, i) => {
        const slide = document.createElement('li');
        const img = document.createElement('img');
        const small = link.querySelector('img');
        img.alt = small?.alt ?? '';
        // Od razu wersja ze strony, a oryginal podmieniamy, gdy sie wczyta.
        img.src = small?.currentSrc || small?.src || link.href;
        const full = new Image();
        full.onload = () => { img.src = full.src; };
        full.fetchPriority = i === start ? 'high' : 'low';
        full.src = link.href;
        slide.append(img);
        track.append(slide);
    });

    track.addEventListener('scroll', () => sync(dialog), { passive: true });
    dialog.addEventListener('click', (event) => {
        // Klikniecie obok zdjecia zamyka podglad.
        if (event.target.closest('[data-as-preview-close]') || !event.target.closest('img, button')) dialog.close();
    });
    dialog.addEventListener('keydown', (event) => {
        const step = { ArrowLeft: -1, ArrowRight: 1 }[event.key];
        if (!step || !many) return;
        event.preventDefault();
        goTo(dialog, indexOf(track) + step);
    });
    const onResize = () => goTo(dialog, Number(dialog.dataset.asIndex || 0), 'instant');
    window.addEventListener('resize', onResize);
    dialog.addEventListener('close', () => {
        window.removeEventListener('resize', onResize);
        goTo(source, Number(dialog.dataset.asIndex || 0), 'instant');
        dialog.remove();
    });

    document.body.append(dialog);
    dialog.showModal();
    goTo(dialog, start, 'instant');
    sync(dialog);
    dialog.querySelector('[data-as-preview-close]').focus({ preventScroll: true });
}

document.addEventListener('click', (event) => {
    const root = event.target.closest('[data-as-gallery], .as-preview');
    if (!root) return;

    const step = event.target.closest('[data-as-gallery-step]');
    if (step) {
        goTo(root, indexOf(trackOf(root)) + Number(step.dataset.asGalleryStep));
        return;
    }
    const thumb = event.target.closest('[data-as-gallery-go]');
    if (thumb) {
        goTo(root, Number(thumb.dataset.asGalleryGo));
        return;
    }

    const selector = '[data-as-gallery-open], .as-gallery__main';
    const link = event.target.closest(selector);
    // Ctrl/Shift/srodkowy przycisk: zwykle otwarcie zdjecia w nowej karcie.
    if (!link || event.ctrlKey || event.metaKey || event.shiftKey || !window.HTMLDialogElement) return;
    event.preventDefault();
    const links = [...root.querySelectorAll(selector)];
    openPreview(root, links, links.indexOf(link));
});

// "scroll" nie babelkuje, dlatego faza przechwytywania.
document.addEventListener('scroll', (event) => {
    if (event.target instanceof Element && event.target.matches('[data-as-gallery] [data-as-gallery-track]')) {
        sync(event.target.closest('[data-as-gallery]'));
    }
}, { capture: true, passive: true });
