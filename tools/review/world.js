const statusLine = document.querySelector('#saved');
const launch = document.querySelector('#launch');
let timer;
const arenas = [
  ['train', 'Midnight Express', 'Exposed rails', 'Both ends of the train are open. Slide under the low sign or drop to the running board. A fall onto the rails is fatal.'],
  ['concert', 'Neon Concert', 'DJ flame jets', 'The crowd dances along as the speakers trade places. When the DJ raises both paws, jump or leave the two striped floor vents before the flames erupt.'],
  ['skyhook', 'Skyhook Construction', 'Tower crane', 'Follow the dotted route to the next dock. Ride the girder across or climb the fixed steps to the crown.'],
  ['harbour', 'Frozen Harbour', 'Cracking ice', 'A loaded floe fractures under your paws. Run for the quay or use the lower shelf while the ice refreezes.'],
  ['storm', 'Storm Tower', 'Live conductor', 'Watch the spark run along the green strip. Jump before the lightning strikes or wait on a pink platform.'],
  ['flood', 'Flood District', 'Rising canal', 'The rising tide pulls the grates under. Climb the outer steps or wait on the bottom shelf until the canal drains.'],
  ['rain', 'Rain Relay', 'Drain surge', 'Amber chevrons point down the new shortcut. Jump the wave and watch for the next one from the opposite end.', 'Sunset Relay'],
  ['snow', 'Snow Pass', 'Sagging bridge', 'The lower bridge sinks as its snow cracks. Jump to the shrine steps before it falls away.', 'Petal Pass'],
  ['eruption', 'Eruption Pit', 'Lava raft', 'Twin vents give way to a central raft. Board when the arrows appear and ride up to the rim.', 'Cinder Pit'],
  ['dark', 'Dark Orbit', 'Power cuts', 'Watch the split power ring. The flashing half marks the next walkway to go dark. Cross early or retreat to the rim.', 'Orbit Nine']
];
arenas.forEach(([key, title, rule, hint, base], i) => {
  const section = document.querySelector(i < 2 ? '#pair' : i < 6 ? '#places' : '#remixes');
  const card = document.createElement('article');
  card.innerHTML = `<img src="/frames/${key}" alt="${title} gameplay">
    <div><small>${String(i+1).padStart(2,'0')} &nbsp; / &nbsp; ${rule.toUpperCase()}</small>
    <h2>${title}</h2><p>${hint}</p><aside><button data-mode="${key}">Practice</button></aside></div>`;
  if (base) {
    const button = document.createElement('button');
    const image = card.querySelector('img');
    let original = false;
    button.textContent = 'Show ' + base;
    button.onclick = () => {
      original = !original;
      image.src = '/frames/' + key + (original ? '-original' : '');
      image.alt = original ? base + ' original layout' : title + ' gameplay';
      button.textContent = 'Show ' + (original ? title : base);
    };
    card.querySelector('aside').append(button);
  }
  section.append(card);
});
const note = document.querySelector('textarea');
let item, record;
function showDecision() {
  statusLine.textContent = record ? (record.state === 'approved' ? 'Tour approved' : 'Changes requested') +
    ' · Saved locally ' + new Date(record.updated).toLocaleString() : 'Awaiting your review';
}
async function load() {
  const data = await (await fetch('/api/review')).json();
  item = data.items[0];
  record = data.feedback[item.id]?.[item.revision];
  document.querySelector('#build').textContent = item.revision.slice(0, 8);
  note.value = record?.note || '';
  document.querySelectorAll('[data-state]').forEach(button => button.disabled = false);
  showDecision();
}
document.querySelectorAll('[data-mode],[data-state]').forEach(button => {
  button.onclick = async () => {
    const {mode, state} = button.dataset;
    try {
      const response = await fetch(mode ? '/api/play' : '/api/review', {
        method: 'POST', headers: {'Content-Type':'application/json', 'X-Review':'phase7'},
        body: JSON.stringify(mode ? {mode} : {...item, updated:record?.updated, state, note:note.value})
      });
      const result = await response.json();
      if (!response.ok) throw new Error(result.error);
      if (mode) {
        launch.textContent = result.message;
        clearTimeout(timer);
        timer = setTimeout(() => {launch.textContent = '';}, 6000);
      }
      else { record = result; showDecision(); }
    } catch (error) { (mode ? launch : statusLine).textContent = error.message; }
  };
});
load().catch(error => {statusLine.textContent = error.message;});
