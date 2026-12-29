// AgroSello: drobne interakcje nowych funkcji (wysylka dzis, zdjecia w zapytaniu, wymiary, NIP).

function initCutoff() {
    document.querySelectorAll('[data-as-cutoff]').forEach((el) => {
        const [h, m] = el.dataset.asCutoff.split(':').map(Number);
        const out = el.querySelector('[data-as-cutoff-left]');
        const tick = () => {
            const now = new Date();
            const cutoff = new Date(now);
            cutoff.setHours(h, m || 0, 0, 0);
            const left = Math.floor((cutoff - now) / 60000);
            if (left <= 0) {
                el.textContent = 'Zamówienia złożone teraz wyślemy w następny dzień roboczy.';
                return false;
            }
            const hours = Math.floor(left / 60);
            out.textContent = `${hours ? `${hours} godz. ` : ''}${left % 60} min`;
            return true;
        };
        if (tick()) {
            const timer = setInterval(() => { if (!tick()) clearInterval(timer); }, 30000);
        }
    });
}

function initDropFiles() {
    document.querySelectorAll('[data-as-drop]').forEach((drop) => {
        const input = drop.querySelector('[data-as-drop-input]');
        const list = drop.querySelector('[data-as-drop-files]');
        const show = () => {
            const files = [...input.files];
            list.textContent = files.length ? `Wybrane: ${files.map((f) => f.name).join(', ')}` : '';
            drop.classList.toggle('has-files', files.length > 0);
        };
        input.addEventListener('change', show);
        ['dragenter', 'dragover'].forEach((t) => drop.addEventListener(t, (e) => { e.preventDefault(); drop.classList.add('is-over'); }));
        ['dragleave', 'drop'].forEach((t) => drop.addEventListener(t, () => drop.classList.remove('is-over')));
        drop.addEventListener('drop', (e) => {
            e.preventDefault();
            if (e.dataTransfer?.files?.length) {
                input.files = e.dataTransfer.files;
                show();
            }
        });
    });
}

function initDimensions() {
    const form = document.querySelector('[data-as-dims]');
    if (!form) return;
    const apply = () => {
        const checked = form.querySelector('input[name="typ"]:checked');
        const dims = (checked?.dataset.dims || 'd,D,B,L').split(',');
        form.querySelectorAll('[data-dim]').forEach((field) => {
            const visible = dims.includes(field.dataset.dim);
            field.hidden = !visible;
            if (!visible) field.querySelector('input').value = '';
        });
    };
    form.addEventListener('change', (e) => { if (e.target.name === 'typ') apply(); });
    apply();
}

function initNip() {
    const form = document.querySelector('[data-as-nip-form]');
    if (!form) return;
    const input = form.querySelector('[data-as-nip]');
    const name = form.querySelector('[data-as-nip-name]');
    const status = form.querySelector('[data-as-nip-status]');
    const button = form.querySelector('[data-as-nip-fetch]');
    const fetchCompany = async () => {
        const nip = input.value.replace(/\D/g, '');
        if (nip.length !== 10) {
            status.textContent = 'NIP ma 10 cyfr.';
            return;
        }
        button.disabled = true;
        status.textContent = 'Sprawdzam w wykazie podatników VAT…';
        try {
            const res = await fetch(form.dataset.lookupUrl.replace('0000000000', nip), { headers: { Accept: 'application/json' } });
            const data = await res.json();
            if (res.ok) {
                if (!name.value) name.value = data.name;
                status.textContent = `Znaleziono: ${data.name}${data.address ? `, ${data.address}` : ''}${data.vatStatus ? ` (VAT: ${data.vatStatus})` : ''}`;
            } else {
                status.textContent = data.error || 'Nie udało się pobrać danych – wpisz nazwę ręcznie.';
            }
        } catch {
            status.textContent = 'Brak połączenia – wpisz nazwę ręcznie.';
        } finally {
            button.disabled = false;
        }
    };
    button.addEventListener('click', fetchCompany);
    input.addEventListener('blur', () => { if (!name.value && input.value.replace(/\D/g, '').length === 10) fetchCompany(); });
}

// Kopiowanie numerow czesci (delegacja - dziala tez po przerysowaniu komponentu Live).
function initCopy() {
    const fallback = (text) => {
        const area = Object.assign(document.createElement('textarea'), { value: text });
        area.setAttribute('readonly', '');
        area.style.cssText = 'position:fixed;opacity:0';
        document.body.appendChild(area);
        area.select();
        try { document.execCommand('copy'); } catch { /* brak wsparcia - numer i tak jest widoczny */ }
        area.remove();
    };
    document.addEventListener('click', (event) => {
        const btn = event.target.closest('[data-as-copy]');
        if (!btn) return;
        const text = btn.dataset.asCopy;
        // Najpierw reakcja (nie czekamy na schowek - bywa wolny albo pyta o zgode).
        btn.asCopyLabel ??= btn.getAttribute('aria-label');
        btn.classList.add('is-copied');
        btn.setAttribute('aria-label', 'Skopiowano');
        clearTimeout(btn.asCopyTimer);
        btn.asCopyTimer = setTimeout(() => {
            btn.classList.remove('is-copied');
            if (btn.asCopyLabel) btn.setAttribute('aria-label', btn.asCopyLabel); else btn.removeAttribute('aria-label');
        }, 1600);
        if (navigator.clipboard?.writeText) {
            navigator.clipboard.writeText(text).catch(() => fallback(text));
        } else {
            fallback(text);
        }
    });
}

// Podswietla w nawigacji sekcje, ktora jest aktualnie czytana.
function initProductTabs() {
    const nav = document.querySelector('[data-as-ptabs]');
    if (!nav || !('IntersectionObserver' in window)) return;
    const links = new Map([...nav.querySelectorAll('a[href^="#"]')].map((a) => [a.getAttribute('href').slice(1), a]));
    const sections = [...links.keys()].map((id) => document.getElementById(id)).filter(Boolean);
    const visible = new Set();
    const update = () => {
        const current = sections.find((s) => visible.has(s.id));
        links.forEach((a, id) => {
            const active = current && id === current.id;
            a.classList.toggle('is-active', !!active);
            if (active) { a.setAttribute('aria-current', 'location'); a.scrollIntoView({ block: 'nearest', inline: 'nearest' }); } else { a.removeAttribute('aria-current'); }
        });
    };
    const observer = new IntersectionObserver((entries) => {
        entries.forEach((e) => (e.isIntersecting ? visible.add(e.target.id) : visible.delete(e.target.id)));
        update();
    }, { rootMargin: '-80px 0px -55% 0px' });
    sections.forEach((s) => observer.observe(s));
}

// Pasek zakupu (telefon i komputer): widoczny zawsze, gdy glownego przycisku nie widac w calosci - takze zaraz
// po wejsciu na strone. Przycisk w pasku uzywa prawdziwego formularza.
function initPdpBar() {
    const bar = document.querySelector('[data-as-pdpbar]');
    const box = document.querySelector('.as-bb--last');
    if (!bar || !box || !('IntersectionObserver' in window)) return;
    const target = box.querySelector('.as-buybtn, .as-notify__row') || box;
    const render = (show) => {
        bar.classList.toggle('is-visible', show);
        bar.setAttribute('aria-hidden', show ? 'false' : 'true');
        bar.querySelectorAll('a, button').forEach((el) => { el.tabIndex = show ? 0 : -1; });
        document.body.classList.toggle('has-pdpbar', show);
    };
    // Dolny margines = wysokosc paska: przycisk schowany pod paskiem nie liczy sie jako widoczny.
    new IntersectionObserver((entries) => {
        render(entries[entries.length - 1].intersectionRatio < 0.95);
    }, { rootMargin: '0px 0px -72px 0px', threshold: [0, 0.95] }).observe(target);
    bar.querySelector('[data-as-pdpbar-buy]')?.addEventListener('click', () => {
        const submit = document.querySelector('.as-buyform [type="submit"]');
        if (submit && !submit.disabled) {
            submit.click();
        } else {
            box.scrollIntoView({ behavior: 'smooth', block: 'center' });
        }
    });
}

// Suma "Razem za N szt." - od razu przy zmianie ilosci (komponent Live przerysuje ja tez po stronie serwera).
function initBuyTotal() {
    const fmt = new Intl.NumberFormat('pl-PL', { style: 'currency', currency: 'PLN' });
    const update = (input) => {
        const form = input.closest('form');
        const box = form?.querySelector('[data-as-buytotal]');
        if (!box) return;
        const qty = Math.max(1, parseInt(input.value, 10) || 1);
        box.hidden = qty < 2;
        box.querySelector('[data-as-buytotal-qty]').textContent = qty;
        box.querySelector('[data-as-buytotal-sum]').textContent = fmt.format((Number(box.dataset.unit) * qty) / 100);
    };
    ['input', 'change'].forEach((type) => document.addEventListener(type, (e) => {
        if (e.target.matches?.('.as-buyform .as-qty__input')) update(e.target);
    }));
}

// "Wyslij komus": natywne udostepnianie na telefonie (WhatsApp/SMS/Messenger), na komputerze link + WhatsApp.
function initShare() {
    document.querySelectorAll('[data-as-share]').forEach((box) => {
        if (!navigator.share) return;
        box.classList.add('has-native');
        box.querySelector('[data-as-share-native]')?.addEventListener('click', () => {
            navigator.share({ title: box.dataset.title, text: box.dataset.title, url: box.dataset.url }).catch(() => {});
        });
    });
}

// Ostatnio ogladane czesci: tylko w tej przegladarce (localStorage), max 8, bez biezacej.
function initRecent() {
    const KEY = 'agrosello.recent';
    const read = () => { try { return JSON.parse(localStorage.getItem(KEY)) || []; } catch { return []; } };
    const write = (list) => { try { localStorage.setItem(KEY, JSON.stringify(list.slice(0, 8))); } catch { /* tryb prywatny */ } };
    const currentEl = document.querySelector('[data-as-recent-current]');
    let current = null;
    if (currentEl) {
        try { current = JSON.parse(currentEl.textContent); } catch { current = null; }
    }
    const section = document.querySelector('[data-as-recent]');
    const list = read().filter((p) => !current || p.code !== current.code);
    if (section && list.length) {
        const ul = section.querySelector('[data-as-recent-list]');
        const esc = (v) => String(v ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
        const icon = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M10.3 4.3c.4-1.8 3-1.8 3.4 0a1.7 1.7 0 0 0 2.6 1.1c1.5-.9 3.3.8 2.4 2.4a1.7 1.7 0 0 0 1 2.5c1.8.4 1.8 3 0 3.4a1.7 1.7 0 0 0-1 2.6c.9 1.5-.9 3.3-2.4 2.4a1.7 1.7 0 0 0-2.6 1c-.4 1.8-3 1.8-3.4 0a1.7 1.7 0 0 0-2.5-1c-1.6.9-3.3-.9-2.4-2.4a1.7 1.7 0 0 0-1.1-2.6c-1.8-.4-1.8-3 0-3.4a1.7 1.7 0 0 0 1.1-2.5c-.9-1.6.8-3.3 2.4-2.4 1 .6 2.3.1 2.5-1.1"/><path d="M9 12a3 3 0 1 0 6 0a3 3 0 0 0-6 0"/></svg>';
        ul.innerHTML = list.map((p) => `<li><a href="${esc(p.url)}"><span class="as-recent__img">${p.image ? `<img src="${esc(p.image)}" alt="" loading="lazy">` : icon}</span><span class="as-recent__txt"><strong>${esc(p.name)}</strong>${p.number ? `<small>${esc(p.number)}</small>` : ''}${p.price ? `<span>${esc(p.price)}</span>` : ''}</span></a></li>`).join('');
        section.hidden = false;
        section.querySelector('[data-as-recent-clear]')?.addEventListener('click', () => {
            write(current ? [current] : []);
            section.hidden = true;
        });
    }
    if (current) write([current, ...read().filter((p) => p.code !== current.code)]);
}

function init() {
    initBuyTotal();
    initShare();
    initRecent();
    initCopy();
    initProductTabs();
    initPdpBar();
    initCutoff();
    initDropFiles();
    initDimensions();
    initNip();
}

if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', init);
} else {
    init();
}
