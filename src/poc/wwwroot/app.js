const message = document.querySelector('p');
const login = document.querySelector('a');
const logout = document.querySelector('form');
const more = document.querySelector('#more');
const list = document.querySelector('ul');
const nav = document.querySelector('nav');
const measurements = {
    weight: point => (point.weight.weightGrams / 1000) + ' kg',
    'body-fat': point => point.bodyFat.percentage + '%',
    height: point => (point.height.heightMillimeters / 10) + ' cm'
};
let collection;
let page;
let controller;

function select(tab) {
    controller?.abort();
    collection = tab.value;
    for (const button of nav.children) {
        button.setAttribute('aria-pressed', String(button === tab));
    }
    page = '';
    list.replaceChildren();
    more.hidden = true;
    more.textContent = 'Load more';
    message.textContent = 'Loading…';
    load();
}

function render(point) {
    const row = document.createElement('li');
    const details = document.createElement('small');
    if (collection === 'exercises') {
        const {exercise} = point;
        row.textContent = (exercise.exerciseType || 'Workout').toLowerCase().replaceAll('_', ' ');
        const {startTime, endTime} = exercise.interval;
        details.textContent = new Date(startTime).toLocaleString();
        if (endTime) details.textContent += ' · ' + Math.round((Date.parse(endTime) - Date.parse(startTime)) / 60000) + ' min';
    } else {
        row.textContent = measurements[collection](point);
        const sample = point.bodyFat ?? point.weight ?? point.height;
        details.textContent = new Date(sample.sampleTime.physicalTime).toLocaleString();
    }
    row.append(details);
    return row;
}

async function load() {
    controller = new AbortController();
    const {signal} = controller;
    more.disabled = true;
    try {
        const response = await fetch('/api/' + collection + '?pageToken=' + encodeURIComponent(page), {signal});
        if (response.status === 401) {
            list.replaceChildren();
            login.hidden = false;
            nav.hidden = logout.hidden = more.hidden = true;
            const error = new URLSearchParams(location.search).get('error');
            const notice = error === 'config' ? 'Set the Google credentials described in README.md. '
                : error === 'login' ? 'Google authorization failed or was canceled. ' : '';
            message.textContent = notice + 'Connect Google Health to view weight, body fat, height and workouts. Hanois requests read-only access to health metrics and measurements, activity and fitness.';
            return;
        }
        nav.hidden = logout.hidden = false;
        if (response.status === 403) {
            message.textContent = 'Sign in again to grant read access for this data.';
            login.hidden = false;
            more.hidden = true;
            return;
        }
        if (!response.ok) throw new Error();
        const data = await response.json();
        if (signal.aborted) return;
        list.append(...(data.dataPoints ?? []).map(render));
        page = data.nextPageToken;
        more.hidden = !page;
        message.textContent = list.children.length || page ? '' : 'No records found in Google Health.';
    } catch {
        if (signal.aborted) return;
        message.textContent = 'Couldn’t load data. Check Google Health access and try again.';
        more.textContent = 'Retry';
        more.hidden = false;
    } finally {
        if (!signal.aborted) more.disabled = false;
    }
}
more.onclick = load;
for (const tab of nav.children) tab.onclick = () => select(tab);
select(nav.firstElementChild);
