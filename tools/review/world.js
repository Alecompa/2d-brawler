const statusLine = document.querySelector('[role=status]');
const note = document.querySelector('textarea');
let item, record;
function showDecision() {
  statusLine.textContent = record ? (record.state === 'approved' ? 'Both approved' : 'Changes requested') +
    ' · Saved locally ' + new Date(record.updated).toLocaleString() : 'Awaiting your review';
}
async function load() {
  const data = await (await fetch('/api/review')).json();
  item = data.items[0];
  record = data.feedback[item.id]?.[item.revision];
  document.querySelector('#build').textContent = item.revision.slice(0, 8);
  note.value = record?.note || '';
  showDecision();
}
document.querySelectorAll('button').forEach(button => {
  button.onclick = async () => {
    const {mode, state} = button.dataset;
    try {
      const response = await fetch(mode ? '/api/play' : '/api/review', {
        method: 'POST', headers: {'Content-Type':'application/json', 'X-Review':'phase7'},
        body: JSON.stringify(mode ? {mode} : {...item, updated:record?.updated, state, note:note.value})
      });
      const result = await response.json();
      if (!response.ok) throw new Error(result.error);
      if (mode) statusLine.textContent = result.message;
      else { record = result; showDecision(); }
    } catch (error) { statusLine.textContent = error.message; }
  };
});
load().catch(error => {statusLine.textContent = error.message;});
