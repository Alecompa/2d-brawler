const statusLine = document.querySelector('#saved');
const launch = document.querySelector('#launch');
let timer;
const arenas = [
  ['train', 'Midnight Express', 'Roof chase', 'Chase a rival from the rear coach to the locomotive. Watch the arrows on the catwalks and slide under the LOW sign as it sweeps past. The rails are lethal.'],
  ['concert', 'Neon Concert', 'DJ flame jets', 'The crowd dances along as the speakers trade places. When the DJ raises both paws, jump or leave the two striped floor vents before the flames erupt.'],
  ['skyhook', 'Skyhook Construction', 'Tower crane', 'Follow the dotted route to the next dock. Ride the girder across or climb the fixed steps to the crown.'],
  ['harbour', 'Frozen Harbour', 'Cracking ice', 'Watch the ice beneath the neon ferry. A loaded floe fractures under your paws. Run for the quay or use the lower shelf while the ice refreezes.'],
  ['storm', 'Storm Tower', 'Live conductor', 'Watch the spark run along the green strip. Jump before the lightning strikes or wait on a pink platform.'],
  ['flood', 'Flood District', 'Breath limit', 'The tide pulls the grates under. Use the lighter gravity to jump clear. Surface within 2.5 seconds to refill your air.'],
  ['rain', 'Rain Relay', 'Waterfalls', 'Water pours off both rooftops. Passing through slows you to 45% speed. Take the dry lower route to keep moving at full speed.', 'Sunset Relay'],
  ['snow', 'Snow Pass', 'Sagging bridge', 'The lower bridge sinks as its snow cracks. Jump to the shrine steps before it falls away.', 'Petal Pass'],
  ['eruption', 'Eruption Pit', 'Lava bombs', 'Ride the middle of the raft. Four lava bombs arc onto the marked ledges. Dodge the flight and wait for the splashes to cool.', 'Cinder Pit'],
  ['dark', 'Dark Orbit', 'Asteroid shower', 'As the planet closes in, two asteroids smash the lower bridges. Leave the flashing section before impact. Stick to an outer pad until the bridge rebuilds.', 'Orbit Nine']
];
arenas.forEach(([key, title, rule, hint, base], i) => {
  const section = document.querySelector(i < 2 ? '#pair' : i < 6 ? '#places' : '#remixes');
  const card = document.createElement('article');
  card.id = key;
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
    ' · Saved locally ' + new Date(record.updated).toLocaleString() : 'No further review needed.';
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
