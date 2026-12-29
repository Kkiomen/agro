// Filtry kategorii: po zmianie podmieniamy liste i liczniki bez przeladowania strony.
// Gdy cos pojdzie nie tak, przechodzimy pod ten sam adres zwyklym przejsciem.
let pending = null;

function urlOf(form) {
    const params = new URLSearchParams();
    new FormData(form).forEach((value, key) => {
        if (String(value).trim() !== '') params.append(key, String(value).trim());
    });
    const query = params.toString();
    return form.action.split('?')[0] + (query ? `?${query}` : '');
}

function replaceForm(form, fresh) {
    const focused = form.contains(document.activeElement) ? document.activeElement.id : null;
    const open = [...form.querySelectorAll('details[open]')].map((d) => d.id);
    const scroll = form.querySelector('.as-filters__body')?.scrollTop ?? 0;

    form.innerHTML = fresh.innerHTML;
    open.forEach((id) => document.getElementById(id)?.setAttribute('open', ''));
    const body = form.querySelector('.as-filters__body');
    if (body) body.scrollTop = scroll;
    if (focused) document.getElementById(focused)?.focus({ preventScroll: true });
}

async function load(url, push = true) {
    pending?.abort();
    const request = new AbortController();
    pending = request;
    const results = document.querySelector('[data-as-results]');
    results?.setAttribute('aria-busy', 'true');

    try {
        const response = await fetch(url, { signal: request.signal, credentials: 'same-origin' });
        if (!response.ok) throw new Error(String(response.status));
        const page = new DOMParser().parseFromString(await response.text(), 'text/html');
        const form = document.querySelector('[data-as-filters]');
        const freshForm = page.querySelector('[data-as-filters]');
        const freshResults = page.querySelector('[data-as-results]');
        if (!form || !freshForm || !results || !freshResults) throw new Error('brak listy');

        // Adres najpierw: "Do koszyka" z karty wraca pod biezacy adres.
        if (push) window.history.pushState({ asFilters: true }, '', url);
        results.innerHTML = freshResults.innerHTML;
        replaceForm(form, freshForm);
        results.removeAttribute('aria-busy');
    } catch (error) {
        if (error.name !== 'AbortError') window.location.assign(url);
    }
}

document.addEventListener('change', (event) => {
    const form = event.target.closest?.('[data-as-filters]');
    if (form) load(urlOf(form));
});

document.addEventListener('submit', (event) => {
    const form = event.target.closest?.('[data-as-filters]');
    if (!form) return;
    event.preventDefault();
    // Panel na telefonie zamyka sie, a lista jest juz odswiezona po ostatniej zmianie.
    form.closest('.offcanvas-lg')?.querySelector('[data-bs-dismiss="offcanvas"]')?.click();
    const url = urlOf(form);
    if (new URL(url).search !== window.location.search) load(url);
});

document.addEventListener('click', (event) => {
    const link = event.target.closest('[data-as-filters-link]');
    if (!link || event.ctrlKey || event.metaKey || event.shiftKey || !document.querySelector('[data-as-filters]')) return;
    event.preventDefault();
    load(link.href);
});

// Wstecz/dalej miedzy zestawami filtrow.
if (document.querySelector('[data-as-filters]')) {
    window.addEventListener('popstate', () => load(window.location.href, false));
}
