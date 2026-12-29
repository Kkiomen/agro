// AgroSello: dobor czesci - wybor maszyny, kreator krok po kroku, podpowiedzi wyszukiwarki i schemat ukladu.

function el(tag, className, text) {
    const node = document.createElement(tag);
    if (className) node.className = className;
    if (text) node.textContent = text;
    return node;
}

// Jedna dluga lista maszyn -> marka, model i (gdy trzeba) silnik.
function initPicker(picker) {
    const source = picker.querySelector('[data-picker-source]');
    const select = source.querySelector('select');
    const options = [...select.options].filter((o) => o.value);
    const unique = (list) => [...new Set(list)];

    const field = (label, suffix) => {
        const wrap = el('div', 'as-picker__field');
        const title = el('label', 'form-label', label);
        const control = el('select', 'form-select');
        control.id = `${select.id}-${suffix}`;
        control.required = select.required;
        title.htmlFor = control.id;
        wrap.append(title, control);
        picker.append(wrap);
        return { wrap, control };
    };
    const fill = ({ control }, placeholder, items) => {
        control.replaceChildren(new Option(placeholder, ''), ...items.map(([value, text]) => new Option(text, value)));
        control.disabled = items.length === 0;
    };

    const brand = field('Marka', 'brand');
    const model = field('Model', 'model');
    const engine = field('Silnik', 'engine');
    // Ukryte pole nie moze blokowac wyslania formularza.
    select.required = false;
    source.hidden = true;

    const matching = () => options.filter((o) => o.dataset.brand === brand.control.value && o.dataset.model === model.control.value);
    const onModel = () => {
        const found = model.control.value ? matching() : [];
        const ask = found.length > 1;
        engine.wrap.hidden = !ask;
        fill(engine, 'Wybierz silnik', ask ? found.map((o) => [o.value, `${o.dataset.name} – ${o.dataset.engine}`]) : []);
        select.value = found.length === 1 ? found[0].value : '';
    };
    const onBrand = () => {
        const models = unique(options.filter((o) => o.dataset.brand === brand.control.value).map((o) => o.dataset.model));
        fill(model, 'Wybierz model', models.map((m) => [m, m]));
        if (models.length === 1) [model.control.value] = models;
        onModel();
    };
    fill(brand, 'Wybierz markę', unique(options.map((o) => o.dataset.brand)).map((b) => [b, b]));
    brand.control.addEventListener('change', onBrand);
    model.control.addEventListener('change', onModel);
    engine.control.addEventListener('change', () => { select.value = engine.control.value; });
    onBrand();
}

function initWizard() {
    const root = document.querySelector('[data-as-wizard]');
    if (!root) return;
    const steps = [...root.querySelectorAll('[data-step]')];
    const back = root.querySelector('[data-wizard-back]');
    const labels = { brand: 'Marka', model: 'Model', engine: 'Silnik' };
    const order = Object.keys(labels);

    const show = (path, focus = true) => {
        const step = order[path.length];
        const key = path.length ? path[path.length - 1].key : undefined;
        let current = null;
        steps.forEach((section) => {
            const visible = section.dataset.step === step && (!key || section.dataset.for === key);
            section.hidden = !visible;
            if (visible) current = section;
        });
        order.forEach((name, i) => {
            const label = root.querySelector(`[data-step-label="${name}"]`);
            label.classList.toggle('is-current', i === path.length);
            label.classList.toggle('is-done', i < path.length);
            label.querySelector('[data-step-value]').textContent = path[i]?.value ?? labels[name];
        });
        back.hidden = path.length === 0;
        if (focus) current?.querySelector('button')?.focus({ preventScroll: true });
    };

    root.addEventListener('click', (e) => {
        const button = e.target.closest('[data-go]');
        if (button) {
            const path = [...(window.history.state?.asPath ?? []), { key: button.dataset.key, value: button.dataset.value }];
            window.history.pushState({ asPath: path }, '');
            show(path);
        }
    });
    back.addEventListener('click', () => window.history.back());
    window.addEventListener('popstate', (e) => show(e.state?.asPath ?? []));
    show(window.history.state?.asPath ?? [], false);
}

function initSuggest(form) {
    const input = form.querySelector('input[name="q"]');
    const box = el('div', 'as-suggest');
    box.hidden = true;
    form.append(box);
    const states = { fits: 'Pasuje do Twojej maszyny', not: 'Nie pasuje do Twojej maszyny' };
    let timer = null;
    let controller = null;

    const link = (item, detail, state) => {
        const a = el('a', 'as-suggest__item');
        a.href = item.url;
        const picture = el('span', 'as-suggest__img');
        if (item.image) {
            const img = el('img');
            img.src = item.image;
            img.alt = '';
            picture.append(img);
        }
        const text = el('span', 'as-suggest__text');
        text.append(el('strong', '', item.name));
        if (states[state]) text.append(el('small', `is-${state}`, states[state]));
        a.append(picture, text, el('span', 'as-suggest__detail', detail));
        return a;
    };
    const render = (data) => {
        box.replaceChildren();
        if (data.machines.length) {
            box.append(el('div', 'as-suggest__head', data.machines.length > 1 ? 'Którą masz wersję?' : 'Maszyna'));
            data.machines.forEach((m) => box.append(link(m, m.engine ?? '')));
        }
        if (data.products.length) {
            box.append(el('div', 'as-suggest__head', 'Części'));
            data.products.forEach((p) => box.append(link(p, p.price ?? '', p.fit)));
        }
        if (data.message) box.append(el('div', 'as-suggest__head', data.message));
        if (data.total > data.products.length) {
            const all = el('button', 'as-suggest__all', `Pokaż wszystkie wyniki (${data.total})`);
            all.type = 'submit';
            box.append(all);
        }
        box.hidden = box.childElementCount === 0;
    };

    input.addEventListener('input', () => {
        clearTimeout(timer);
        controller?.abort();
        const q = input.value.trim();
        if (q.length < 2) { box.hidden = true; return; }
        timer = setTimeout(async () => {
            controller = new AbortController();
            try {
                const response = await fetch(`${form.dataset.asSuggest}?${new URLSearchParams(new FormData(form))}`, { signal: controller.signal, headers: { Accept: 'application/json' } });
                if (response.ok) render(await response.json());
            } catch (e) {
                // Podpowiedzi sa dodatkiem: przy bledzie sieci zostaje zwykle wyszukiwanie.
                if (e.name !== 'AbortError') box.hidden = true;
            }
        }, 180);
    });
    form.addEventListener('keydown', (e) => {
        if (e.key === 'Escape') { input.focus(); box.hidden = true; return; }
        if ((e.key !== 'ArrowDown' && e.key !== 'ArrowUp') || box.hidden) return;
        const items = [input, ...box.querySelectorAll('a, button')];
        const next = items.indexOf(document.activeElement) + (e.key === 'ArrowDown' ? 1 : -1);
        if (items[next]) { e.preventDefault(); items[next].focus(); }
    });
    input.addEventListener('focus', () => { if (box.childElementCount) box.hidden = false; });
    document.addEventListener('click', (e) => { if (!form.contains(e.target)) box.hidden = true; });
    form.addEventListener('focusout', (e) => { if (e.relatedTarget && !form.contains(e.relatedTarget)) box.hidden = true; });
}

// Schemat i lista podswietlaja sie nawzajem.
function initScheme() {
    if (!document.querySelector('.as-scheme')) return;
    const mark = (key, on) => document.querySelectorAll(`[data-as-place="${key}"], [data-as-place-link="${key}"]`).forEach((n) => n.classList.toggle('is-hot', on));
    document.querySelectorAll('[data-as-place], [data-as-place-link]').forEach((node) => {
        const key = node.dataset.asPlace || node.dataset.asPlaceLink;
        node.addEventListener('mouseenter', () => mark(key, true));
        node.addEventListener('mouseleave', () => mark(key, false));
    });
}

function init() {
    document.querySelectorAll('[data-as-picker]').forEach(initPicker);
    document.querySelectorAll('[data-as-suggest]').forEach(initSuggest);
    initWizard();
    initScheme();
}

if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', init);
} else {
    init();
}
