// vanta-spawn page. client.lua sends showUi { status, translations }, setupLocations { locations, houses,
// isNew } and setupAppartements { locations, isNew }; the page posts setCam, spawnplayer and chooseAppa.

const IN_GAME = typeof window.GetParentResourceName === 'function';
const $ = (s) => document.querySelector(s);
const root = $('#spawn');

function fit() { root.style.zoom = window.innerHeight / 1080; }
window.addEventListener('resize', fit);
fit();

function post(name, data) {
    if (!IN_GAME) return Promise.resolve();
    return fetch(`https://${GetParentResourceName()}/${name}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify(data),
    }).catch((err) => console.error('vanta-spawn:', err));
}

let translations = {};
const t = (key, fallback) => translations[key] || fallback;
const escapeText = (s) => String(s ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));

// Every option as { type, name, label, sub, icon }. `type` and `name` are what the Lua side expects.
let options = [];
let selected = -1;

function buildOptions(data, kind) {
    options = [];
    if (kind === 'apartments') {
        for (const [name, apt] of Object.entries(data.locations || {})) {
            options.push({ type: 'appartment', name, label: apt.label || name, sub: 'Starting apartment', icon: 'home', group: 'Apartments' });
        }
    } else {
        if (data.isNew !== true) {
            options.push({ type: 'current', name: 'current', label: t('last_location', 'Last location'), sub: 'Where you logged out', icon: 'clock', group: '' });
        }
        for (const [name, spot] of Object.entries(data.locations || {})) {
            options.push({ type: 'normal', name, label: spot.label || name, sub: 'Public spawn', icon: 'pin', group: 'Locations' });
        }
        for (const house of data.houses || []) {
            options.push({ type: 'house', name: house.house, label: house.label || house.house, sub: 'Your house', icon: 'home', group: 'Your houses' });
        }
    }
    selected = -1;
    render();
}

function render() {
    let lastGroup = null;
    $('#list').innerHTML = options.map((o, i) => {
        const header = o.group && o.group !== lastGroup ? `<div class="v-eyebrow spawn__group">${escapeText(o.group)}</div>` : '';
        lastGroup = o.group;
        return `${header}<div class="v-card ${i === selected ? 'is-selected' : ''}" role="option" aria-selected="${i === selected}" data-i="${i}">
            <div class="spawn-icon">${icon(o.icon)}</div>
            <div class="spawn-meta"><b>${escapeText(o.label)}</b><small>${escapeText(o.sub)}</small></div>
        </div>`;
    }).join('');
    const confirm = $('#confirm');
    confirm.disabled = selected < 0;
    confirm.innerHTML = icon('play') + escapeText(t('confirm', 'Spawn here'));
}

function select(i) {
    if (i < 0 || i >= options.length) return;
    selected = i;
    render();
    $('#list').querySelector(`[data-i="${i}"]`)?.scrollIntoView({ block: 'nearest' });
    const o = options[i];
    post('setCam', { posname: o.name, type: o.type }); // fly the camera there
}

function spawn() {
    if (selected < 0) return;
    const o = options[selected];
    root.classList.remove('is-open');
    if (o.type === 'appartment') {
        post('chooseAppa', { appType: o.name });
    } else {
        post('spawnplayer', { spawnloc: o.name, typeLoc: o.type });
    }
}

$('#list').addEventListener('click', (e) => {
    const card = e.target.closest('.v-card');
    if (card) select(Number(card.dataset.i));
});
$('#confirm').addEventListener('click', spawn);
window.addEventListener('keydown', (e) => {
    if (!root.classList.contains('is-open')) return;
    if (e.key === 'ArrowDown') { e.preventDefault(); select(Math.min(options.length - 1, selected + 1)); }
    if (e.key === 'ArrowUp') { e.preventDefault(); select(Math.max(0, selected - 1)); }
    if (e.key === 'Enter') spawn();
});

window.addEventListener('message', (e) => {
    const d = e.data || {};
    switch (d.action) {
        case 'showUi':
            if (d.translations) translations = d.translations;
            $('#title').textContent = t('where_would_you_like_to_start', 'Where would you like to start?');
            root.classList.toggle('is-open', d.status === true);
            render();
            break;
        case 'setupLocations':
            buildOptions(d, 'locations');
            break;
        case 'setupAppartements':
            buildOptions(d, 'apartments');
            break;
    }
});

// Outside the game, show sample places so the look can be checked in a browser
if (!IN_GAME) {
    document.body.style.background = 'radial-gradient(70% 70% at 60% 55%, #12202a, #090c12)';
    const send = (data) => window.dispatchEvent(new MessageEvent('message', { data }));
    send({ action: 'setupLocations', isNew: false, houses: [{ house: 'grove1', label: '12 Grove Street' }],
        locations: { legion: { label: 'Legion Square' }, policedp: { label: 'Police Department' }, paleto: { label: 'Paleto Bay' }, motel: { label: 'Motels' } } });
    send({ action: 'showUi', status: true, translations: { last_location: 'Last Location', confirm: 'Spawn here', where_would_you_like_to_start: 'Where would you like to start?' } });
    select(0);
}

// Accent colour: in game, ask the resource for Config.UI.Accent from vanta-core
if (typeof window.GetParentResourceName === 'function') {
    fetch('https://' + GetParentResourceName() + '/vantaAccent', { method: 'POST', body: '{}' })
        .then(function (r) { return r.json(); })
        .then(function (d) {
            if (d && typeof d.accent === 'string' && /^#[0-9a-f]{3,8}$/i.test(d.accent)) {
                document.documentElement.style.setProperty('--v-accent', d.accent);
            }
        })
        .catch(function () { /* keep the default accent */ });
}
