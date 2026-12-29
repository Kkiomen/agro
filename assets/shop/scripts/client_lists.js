// Okienko "Dodaj do listy": otwierane z kafelka i ze strony towaru, dodaje w tle - klient zostaje tam, gdzie ogladal.
const modal = document.querySelector('[data-as-listmodal]');
const part = (name) => modal.querySelector(`[data-${name}]`);
let product = '';
let opened = 0;

function showError(text) {
    part('error').textContent = text;
    part('error').hidden = text === '';
}

function search(value) {
    const words = value.toLowerCase().split(/\s+/).filter(Boolean);
    const rows = [...part('lists').children];
    rows.forEach((row) => { row.hidden = !words.every((word) => row.textContent.toLowerCase().includes(word)); });
    part('none').hidden = rows.some((row) => !row.hidden);
}

function reset() {
    showError('');
    part('pick').hidden = false;
    part('done').hidden = true;
    part('search').value = '';
    search('');
}

/** Lista (nowa albo uzyta ponownie) trafia na gore - przy kolejnych czesciach jest od razu pod reka. */
function promote(list) {
    let row = part('lists').querySelector(`button[value="${list.id}"]`)?.closest('li');
    if (!row) {
        row = part('choice').content.querySelector('li').cloneNode(true);
        row.querySelector('button').value = list.id;
        row.querySelector('strong').textContent = list.name;
        row.querySelector('small').textContent = list.forWhom;
    }
    part('lists').prepend(row);
    const count = part('lists').children.length;
    part('existing').hidden = false;
    part('new').open = false;
    part('search').hidden = count <= 6;
    document.querySelectorAll('.as-headlists__count').forEach((badge) => {
        badge.textContent = count;
        badge.hidden = false;
        badge.closest('a').setAttribute('aria-label', `Listy zakupowe (${count})`);
    });
}

async function add(form, submitter) {
    const visit = opened;
    const data = new FormData(form);
    if (submitter?.name) data.set(submitter.name, submitter.value);
    data.set('product', product);
    data.set('quantity', String(Math.max(1, parseInt(part('quantity').value, 10) || 1)));
    const buttons = [...modal.querySelectorAll('[data-pick] button')];
    buttons.forEach((button) => { button.disabled = true; });
    showError('');
    try {
        const response = await fetch(form.action, { method: 'POST', body: data, headers: { Accept: 'application/json', 'X-Requested-With': 'XMLHttpRequest' } });
        // Po wygasnieciu sesji serwer odsyla strone logowania zamiast JSON.
        if (response.redirected || response.status === 401 || response.status === 403) {
            if (visit === opened) showError('Sesja wygasła. Odśwież stronę i zaloguj się ponownie.');
            return;
        }
        if (!response.ok) throw new Error(String(response.status));
        const result = await response.json();
        promote(result.list);
        form.reset();
        if (visit !== opened) return;
        part('message').textContent = result.message;
        part('show-list').href = result.list.url;
        part('pick').hidden = true;
        part('done').hidden = false;
        part('done').focus();
    } catch {
        if (visit === opened) showError('Nie udało się dodać części. Spróbuj jeszcze raz.');
    } finally {
        buttons.forEach((button) => { button.disabled = false; });
    }
}

if (modal) {
    modal.addEventListener('show.bs.modal', (event) => {
        const trigger = event.relatedTarget;
        if (!trigger) return;
        opened += 1;
        product = trigger.dataset.product;
        part('product-name').textContent = trigger.dataset.name;
        const login = part('login');
        if (login) {
            login.href = `${login.dataset.login}?product=${encodeURIComponent(product)}`;
            return;
        }
        reset();
        const chosen = 'pageQuantity' in trigger.dataset ? document.querySelector('.as-buyform .as-qty__input') : null;
        part('quantity').value = String(Math.max(1, parseInt(chosen?.value, 10) || 1));
    });
    modal.addEventListener('submit', (event) => {
        if (!event.target.matches('[data-as-addlist]')) return;
        event.preventDefault();
        add(event.target, event.submitter);
    });
    modal.addEventListener('input', (event) => { if (event.target.matches('[data-search]')) search(event.target.value); });
    // Enter w wyszukiwarce nie moze wybrac pierwszej listy z brzegu.
    modal.addEventListener('keydown', (event) => { if (event.key === 'Enter' && event.target.matches('[data-search]')) event.preventDefault(); });

    // Powrot po zalogowaniu: okienko otwiera sie samo dla tej samej czesci.
    if (window.location.hash === '#dodaj-do-listy') {
        window.addEventListener('load', () => {
            document.getElementById('dodaj-do-listy')?.click();
            window.history.replaceState(window.history.state, '', window.location.pathname + window.location.search);
        }, { once: true });
    }
}
