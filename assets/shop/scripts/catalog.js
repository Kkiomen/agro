// Katalogi czesci: filtrowanie list oraz interaktywny rysunek rozstrzelony (powiekszanie, przesuwanie, numery <-> lista).

const normalize = (text) => text.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/ł/g, 'l').trim();
// Numer wpisany bez kresek, kropek i spacji tez ma pasowac: 0133030510 = 0133-030-510.20
const compact = (text) => text.replace(/[\s\-./_]+/g, '');
const matches = (text, query) => {
    const t = normalize(text);
    if (t.includes(query)) return true;
    const q = compact(query);
    return q.length >= 4 && /\d/.test(q) && compact(t).includes(q);
};

// ---------- Filtr listy maszyn ----------
function initListFilter(input) {
    const root = document.querySelector(input.dataset.asFilterInput);
    if (!root) return;
    const items = [...root.querySelectorAll('[data-as-filter-item]')];
    const groups = [...root.querySelectorAll('[data-as-filter-group]')];
    const empty = root.querySelector('[data-as-filter-empty]');

    input.addEventListener('input', () => {
        const query = normalize(input.value);
        items.forEach((item) => { item.hidden = query !== '' && !normalize(item.dataset.text || '').includes(query); });
        groups.forEach((group) => { group.hidden = ![...group.querySelectorAll('[data-as-filter-item]')].some((item) => !item.hidden); });
        if (empty) empty.hidden = items.some((item) => !item.hidden);
    });
}

// ---------- Szukanie w katalogu maszyny ----------
function initMachineSearch(input) {
    const results = document.querySelector('[data-as-machine-results]');
    if (!results) return;
    const items = [...results.querySelectorAll('li[data-text]')];
    const empty = results.querySelector('[data-as-machine-empty]');

    input.addEventListener('input', () => {
        const query = normalize(input.value);
        results.hidden = query.length < 2;
        let found = 0;
        items.forEach((item) => {
            const match = query.length >= 2 && matches(item.dataset.text, query);
            item.hidden = !match;
            if (match) found += 1;
        });
        if (empty) empty.hidden = found > 0;
    });
}

// ---------- Rysunek rozstrzelony ----------
const MIN_ZOOM = 1;
const MAX_ZOOM = 5;
const RATIO = 640 / 1000;

function initViewer(viewer) {
    const diagram = viewer.querySelector('[data-as-diagram]');
    const stage = viewer.querySelector('[data-as-stage]');
    const canvas = viewer.querySelector('[data-as-canvas]');
    const hots = [...viewer.querySelectorAll('[data-as-hot]')];
    const parts = [...viewer.querySelectorAll('[data-as-part]')];
    const hint = viewer.querySelector('[data-as-hint]');
    const reduceMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

    const state = { zoom: 1, x: 0, y: 0, baseW: 0, baseH: 0 };
    const hotsFor = (number) => hots.filter((hot) => hot.dataset.asHot === number);
    const partsFor = (number) => parts.filter((part) => part.dataset.asPart === number);
    const shapes = [...viewer.querySelectorAll('[data-as-canvas] [data-part]')];
    const shapesFor = (number) => shapes.filter((shape) => shape.dataset.part === number);
    const card = viewer.querySelector('[data-as-card]');
    const cardEmpty = viewer.querySelector('[data-as-card-empty]');
    const side = viewer.querySelector('[data-as-side]');

    // --- geometria ---
    function layout() {
        const width = stage.clientWidth;
        const height = stage.clientHeight;
        state.baseW = Math.min(width, height / RATIO);
        state.baseH = state.baseW * RATIO;
        canvas.style.width = `${state.baseW}px`;
        clampAndApply();
    }

    function clampAndApply(animate = false) {
        const width = stage.clientWidth;
        const height = stage.clientHeight;
        const scaledW = state.baseW * state.zoom;
        const scaledH = state.baseH * state.zoom;
        state.x = scaledW <= width ? (width - scaledW) / 2 : Math.min(0, Math.max(width - scaledW, state.x));
        state.y = scaledH <= height ? (height - scaledH) / 2 : Math.min(0, Math.max(height - scaledH, state.y));
        canvas.classList.toggle('is-animating', animate && !reduceMotion);
        canvas.style.transform = `translate(${state.x}px, ${state.y}px) scale(${state.zoom})`;
        canvas.style.setProperty('--z', String(state.zoom));
        stage.classList.toggle('is-zoomed', state.zoom > 1.01);
    }

    function zoomAt(nextZoom, clientX, clientY, animate = true) {
        const rect = stage.getBoundingClientRect();
        const px = (clientX ?? rect.left + rect.width / 2) - rect.left;
        const py = (clientY ?? rect.top + rect.height / 2) - rect.top;
        const zoom = Math.min(MAX_ZOOM, Math.max(MIN_ZOOM, nextZoom));
        state.x = px - ((px - state.x) / state.zoom) * zoom;
        state.y = py - ((py - state.y) / state.zoom) * zoom;
        state.zoom = zoom;
        clampAndApply(animate);
    }

    function centerOn(hot) {
        if (state.zoom <= 1.01) return;
        const px = (parseFloat(hot.style.left) / 100) * state.baseW * state.zoom;
        const py = (parseFloat(hot.style.top) / 100) * state.baseH * state.zoom;
        state.x = stage.clientWidth / 2 - px;
        state.y = stage.clientHeight / 2 - py;
        clampAndApply(true);
    }

    // --- zaznaczanie pozycji ---
    function select(number, source) {
        hots.forEach((hot) => hot.classList.toggle('is-active', hot.dataset.asHot === number));
        parts.forEach((part) => part.classList.toggle('is-active', part.dataset.asPart === number));
        hots.forEach((hot) => hot.setAttribute('aria-pressed', String(hot.dataset.asHot === number)));
        shapes.forEach((shape) => shape.classList.toggle('is-active', shape.dataset.part === number));
        canvas.classList.add('has-active');
        history.replaceState(null, '', `#poz-${number}`);

        if (card) {
            card.replaceChildren(...partsFor(number).map((part) => part.querySelector('template')).filter(Boolean).map((tpl) => tpl.content.cloneNode(true)));
            card.hidden = false;
            if (cardEmpty) cardEmpty.hidden = true;
        }

        const [hot] = hotsFor(number);
        // Na telefonie karta jest pod rysunkiem - przewijamy do niej; na duzym ekranie jest obok.
        if (source === 'diagram' && side && window.matchMedia('(max-width: 991.98px)').matches) {
            side.scrollIntoView({ block: 'nearest', behavior: reduceMotion ? 'auto' : 'smooth' });
        }
        if (source === 'list' && hot) {
            centerOn(hot);
            const rect = diagram.getBoundingClientRect();
            if (rect.bottom < 80 || rect.top > window.innerHeight - 80) {
                diagram.scrollIntoView({ block: 'start', behavior: reduceMotion ? 'auto' : 'smooth' });
            }
            hot.classList.remove('is-ping');
            void hot.offsetWidth; // restart animacji
            hot.classList.add('is-ping');
        }
    }

    const setHover = (number, on) => {
        hotsFor(number).forEach((hot) => hot.classList.toggle('is-hover', on));
        partsFor(number).forEach((part) => part.classList.toggle('is-hover', on));
        shapesFor(number).forEach((shape) => shape.classList.toggle('is-hover', on));
    };

    shapes.forEach((shape) => {
        shape.addEventListener('click', () => { if (!dragMoved) select(shape.dataset.part, 'diagram'); });
        shape.addEventListener('mouseenter', () => setHover(shape.dataset.part, true));
        shape.addEventListener('mouseleave', () => setHover(shape.dataset.part, false));
    });

    hots.forEach((hot) => {
        hot.addEventListener('click', (event) => {
            if (dragMoved) { event.preventDefault(); return; }
            select(hot.dataset.asHot, 'diagram');
        });
        hot.addEventListener('mouseenter', () => setHover(hot.dataset.asHot, true));
        hot.addEventListener('mouseleave', () => setHover(hot.dataset.asHot, false));
    });

    parts.forEach((part) => {
        part.addEventListener('mouseenter', () => setHover(part.dataset.asPart, true));
        part.addEventListener('mouseleave', () => setHover(part.dataset.asPart, false));
        part.addEventListener('click', (event) => {
            if (event.target.closest('a, input, form, button:not([data-as-select])')) return;
            select(part.dataset.asPart, 'list');
        });
    });

    // --- narzedzia ---
    viewer.querySelectorAll('[data-as-zoom]').forEach((button) => {
        button.addEventListener('click', () => {
            const action = button.dataset.asZoom;
            if (action === 'fit') { state.zoom = 1; clampAndApply(true); return; }
            zoomAt(state.zoom * (action === 'in' ? 1.5 : 1 / 1.5));
        });
    });

    const fullscreenButton = viewer.querySelector('[data-as-fullscreen]');
    if (fullscreenButton && !document.fullscreenEnabled) fullscreenButton.hidden = true;
    fullscreenButton?.addEventListener('click', () => {
        if (document.fullscreenElement) document.exitFullscreen();
        else diagram.requestFullscreen?.();
    });
    document.addEventListener('fullscreenchange', () => {
        diagram.classList.toggle('is-fullscreen', document.fullscreenElement === diagram);
        state.zoom = 1;
        requestAnimationFrame(layout);
    });

    stage.addEventListener('wheel', (event) => {
        if (!event.ctrlKey && !event.metaKey) {
            hint?.classList.add('is-flash');
            clearTimeout(hint?.flashTimer);
            if (hint) hint.flashTimer = setTimeout(() => hint.classList.remove('is-flash'), 900);
            return;
        }
        event.preventDefault();
        zoomAt(state.zoom * (event.deltaY < 0 ? 1.2 : 1 / 1.2), event.clientX, event.clientY, false);
    }, { passive: false });

    stage.addEventListener('dblclick', (event) => {
        if (event.target.closest('[data-as-hot], [data-part]')) return;
        zoomAt(state.zoom < MAX_ZOOM ? state.zoom * 2 : 1, event.clientX, event.clientY);
    });

    // --- przesuwanie i szczypanie ---
    const pointers = new Map();
    let dragMoved = false;
    let start = null;

    stage.addEventListener('pointerdown', (event) => {
        pointers.set(event.pointerId, { x: event.clientX, y: event.clientY });
        dragMoved = false;
        if (pointers.size === 1) {
            start = { x: event.clientX, y: event.clientY, tx: state.x, ty: state.y };
        } else if (pointers.size === 2) {
            const [a, b] = [...pointers.values()];
            start = { distance: Math.hypot(a.x - b.x, a.y - b.y), zoom: state.zoom };
        }
    });

    stage.addEventListener('pointermove', (event) => {
        if (!pointers.has(event.pointerId) || !start) return;
        pointers.set(event.pointerId, { x: event.clientX, y: event.clientY });

        if (pointers.size === 2 && start.distance) {
            const [a, b] = [...pointers.values()];
            dragMoved = true;
            zoomAt(start.zoom * (Math.hypot(a.x - b.x, a.y - b.y) / start.distance), (a.x + b.x) / 2, (a.y + b.y) / 2, false);
            return;
        }

        if (pointers.size === 1 && state.zoom > 1.01 && start.tx !== undefined) {
            const dx = event.clientX - start.x;
            const dy = event.clientY - start.y;
            if (!dragMoved && Math.hypot(dx, dy) < 5) return;
            if (!dragMoved) stage.setPointerCapture(event.pointerId);
            dragMoved = true;
            stage.classList.add('is-dragging');
            state.x = start.tx + dx;
            state.y = start.ty + dy;
            clampAndApply(false);
        }
    });

    const endPointer = (event) => {
        pointers.delete(event.pointerId);
        stage.classList.remove('is-dragging');
        if (pointers.size === 0) start = null;
        setTimeout(() => { dragMoved = false; }, 0);
    };
    stage.addEventListener('pointerup', endPointer);
    stage.addEventListener('pointercancel', endPointer);

    // --- filtry listy ---
    const filterInput = viewer.querySelector('[data-as-parts-filter]');
    const onlyShop = viewer.querySelector('[data-as-only-shop]');
    const emptyInfo = viewer.querySelector('[data-as-parts-empty]');

    function applyFilters() {
        const query = normalize(filterInput?.value || '');
        let visible = 0;
        const shown = new Set();
        parts.forEach((part) => {
            const show = (query === '' || matches(part.dataset.text, query))
                && (!onlyShop?.checked || part.classList.contains('as-part--shop'));
            part.hidden = !show;
            if (show) { visible += 1; shown.add(part.dataset.asPart); }
        });
        hots.forEach((hot) => hot.classList.toggle('is-dim', !shown.has(hot.dataset.asHot)));
        shapes.forEach((shape) => shape.classList.toggle('is-dim', !shown.has(shape.dataset.part)));
        if (emptyInfo) emptyInfo.hidden = visible > 0;
    }
    filterInput?.addEventListener('input', applyFilters);
    onlyShop?.addEventListener('change', applyFilters);

    // --- start ---
    new ResizeObserver(layout).observe(stage);
    layout();

    const fromHash = decodeURIComponent(window.location.hash.replace(/^#poz-/, ''));
    if (fromHash && partsFor(fromHash).length > 0) {
        select(fromHash, 'hash');
        // Przegladarka sama zjechalaby do wiersza tabeli - pokazujemy rysunek z zaznaczona czescia.
        const show = () => requestAnimationFrame(() => viewer.scrollIntoView({ block: 'start' }));
        if (document.readyState === 'complete') show(); else window.addEventListener('load', show, { once: true });
    }
}

function initBuyForms() {
    document.addEventListener('submit', (event) => {
        const form = event.target;
        if (!(form instanceof HTMLFormElement) || !form.matches('[data-as-buy]')) return;
        const button = form.querySelector('button[type="submit"]');
        if (button) {
            button.disabled = true;
            button.classList.add('is-loading');
            button.setAttribute('aria-busy', 'true');
        }
    });
}

function init() {
    document.querySelectorAll('[data-as-filter-input]').forEach(initListFilter);
    document.querySelectorAll('[data-as-machine-search]').forEach(initMachineSearch);
    document.querySelectorAll('[data-as-viewer]').forEach(initViewer);
    document.querySelectorAll('[data-as-cx-input]').forEach(initCatalogIndex);
}

initBuyForms();
if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', init);
else init();

// ---------- Strona listy katalogow: marka + szukanie maszyn i czesci ----------
function initCatalogIndex(input) {
    const machines = [...document.querySelectorAll('[data-as-cx-machine]')];
    const groups = [...document.querySelectorAll('[data-as-cx-group]')];
    const brandButtons = [...document.querySelectorAll('[data-as-cx-brand]')];
    const partsBox = document.querySelector('[data-as-cx-parts]');
    const parts = partsBox ? [...partsBox.querySelectorAll('li[data-text]')] : [];
    const more = document.querySelector('[data-as-cx-more]');
    const empty = document.querySelector('[data-as-cx-empty]');
    const echo = document.querySelector('[data-as-cx-echo]');
    const LIMIT = 8;
    let brand = '';

    function apply() {
        const query = normalize(input.value);
        let visibleMachines = 0;
        machines.forEach((row) => {
            const show = (brand === '' || row.dataset.brand === brand) && (query === '' || normalize(row.dataset.text).includes(query));
            row.hidden = !show;
            if (show) visibleMachines += 1;
        });
        groups.forEach((group) => { group.hidden = !group.querySelector('[data-as-cx-machine]:not([hidden])'); });

        // Kazde slowo musi wystapic (z grubsza bez koncowek fleksyjnych), a co najmniej jedno w nazwie lub numerze czesci.
        const tokens = query.split(/\s+/).filter((t) => t.length >= 2).map((t) => (t.length >= 5 ? t.slice(0, -1) : t));
        let found = 0;
        parts.forEach((item) => {
            const text = normalize(item.dataset.text);
            const name = normalize(item.dataset.name || '');
            const match = tokens.length > 0 && ((tokens.every((t) => text.includes(t)) && tokens.some((t) => name.includes(t))) || (/\d/.test(query) && matches(name, query)));
            item.hidden = !match || found >= LIMIT;
            if (match) found += 1;
        });
        if (partsBox) partsBox.hidden = found === 0;
        if (more) {
            more.hidden = found <= LIMIT;
            more.textContent = `i ${found - LIMIT} więcej – zawęź wyszukiwanie`;
        }
        if (empty) empty.hidden = visibleMachines > 0 || found > 0;
        if (echo) echo.textContent = input.value;
    }

    brandButtons.forEach((button) => button.addEventListener('click', () => {
        brand = button.dataset.asCxBrand;
        brandButtons.forEach((b) => b.classList.toggle('is-active', b === button));
        brandButtons.forEach((b) => b.setAttribute('aria-pressed', String(b === button)));
        apply();
    }));
    input.addEventListener('input', apply);
    document.addEventListener('keydown', (event) => {
        if (event.key === '/' && !event.target.closest('input, textarea, select')) {
            event.preventDefault();
            input.focus();
        }
    });
}

