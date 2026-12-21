'use strict'
const $ = id => document.getElementById(id)
const labels = {approved: 'Approved', pending: 'Pending', changes: 'Changes'}
const drafts = new Map()
let allItems, items, feedback, group, current, stopPlayer, busy = false, volume = Number(localStorage.getItem('previewVolume') ?? .16)
let phase=4
let context
function element(tag, text, cls) {
  const el = document.createElement(tag)
  el.textContent = text
  if (cls) el.className = cls
  return el
}
async function request(path, payload) {
  const res = await fetch('/api/' + path, payload === undefined ? {} : {
    method:'POST', headers:{'Content-Type':'application/json','X-Review':'phase'+phase},
    body:JSON.stringify(payload)
  })
  const json = await res.json()
  if (!res.ok) throw new Error(json.error)
  return json
}
function decision(item) {
  return feedback[item.id]?.[item.revision] || {state:'pending', note:''}
}
function rows() {
  const filter = $('filter').value
  return items.filter(x => x.group === group && (!filter || decision(x).state === filter))
}
function refresh() {
  const done = items.filter(x => decision(x).state !== 'pending').length
  $('count').textContent = done + ' / ' + items.length + ' reviewed'
  $('progress').max = items.length
  $('progress').value = done
  $('tabs').replaceChildren()
  for (const name of new Set(items.map(x => x.group))) {
    const b = element('button', name)
    b.append(element('small', items.filter(x=>x.group===name).length))
    b.setAttribute('aria-pressed', group === name)
    b.onclick = () => {
      if (busy) return
      group = name
      $('filter').value = ''
      const options = rows()
      select(options.find(x=>decision(x).state==='pending') || options[0])
    }
    $('tabs').append(b)
  }
  $('queue').replaceChildren()
  const list = rows()
  for (const item of list) {
    const row = element('button','','row')
    const state = decision(item).state
    row.setAttribute('aria-current', item === current)
    const thumb = element('span', item.group === 'Music' ? '♫' : '▥','thumb')
    if (item.group === 'Motion' || item.group === 'UI') {
      const img = new Image()
      img.onload = () => {
        const c = element('canvas','','thumb')
        c.width=112
        c.height=72
        const ctx = c.getContext('2d')
        ctx.imageSmoothingEnabled=false
        const h=Math.min(72,Math.round(112*img.naturalHeight/img.naturalWidth))
        ctx.drawImage(img, 0, (72-h)>>1, 112, h)
        thumb.replaceWith(c)
      }
      img.src=item.url
    }
    const name=element('span',item.title,'name')
    name.append(element('small',item.sub))
    row.append(thumb,name,element('span',labels[state],'state '+state))
    row.onclick=()=>select(item,true)
    $('queue').append(row)
  }
  if (!list.length) $('queue').append(element('p','No matching reviews.','state'))
  $('next').disabled = $('prev').disabled = list.length < 2 && list.includes(current) || !list.length
  const record=decision(current)
  $('status').className=record.state
  $('status').textContent=labels[record.state]
  $('reset').hidden=record.state==='pending'
}
function select(item, scroll=false) {
  if(busy) return
  stopPlayer?.()
  stopPlayer=null
  current=item
  $('title').textContent=item.title
  $('category').textContent=item.sub
  $('desc').textContent=item.note
  $('notes').value=drafts.get(item.id) ?? decision(item).note
  $('message').textContent=drafts.has(item.id)?'Unsaved note':''
  const old=Object.entries(feedback[item.id]||{}).filter(([v])=>v!==item.revision)
  $('history').hidden=!old.length
  $('history').lastElementChild.replaceChildren(...old.map(([,rec])=>element('p',rec.updated.slice(0,10)+' · '+labels[rec.state]+' — '+rec.note)))
  refresh()
  const stage=$('preview')
  stage.replaceChildren()
  if(item.group==='UI'){
    const img=new Image()
    img.alt=item.title+' screenshot'
    img.src=item.url
    const enlarge=element('button','','enlarge')
    enlarge.setAttribute('aria-label','Enlarge screenshot')
    enlarge.append(img)
    enlarge.onclick=()=>{
      const full=$('zoom').querySelector('img')
      full.src=img.src
      full.alt=img.alt
      $('zoom').showModal()
    }
    stage.append(enlarge)
  } else if(item.frames) motionPlayer(item,stage)
  else if(item.group==='Motion') {
    const img=new Image()
    img.alt=item.title+' animation'
    img.src=item.url
    const replay=element('button','↻ Replay','freeze')
    replay.onclick=()=>{img.src=item.url+'&replay='+Date.now()}
    stage.append(img,replay)
  } else audioPlayer(item,stage)
  if(scroll && innerWidth<=760) $('tabs').scrollIntoView({block:'start'})
}
function sheetView(item,stage){
  const view=element('canvas','','stills')
  view.setAttribute('aria-label',item.title+' animation')
  const sheet=new Image()
  let index=0
  function show(frame){
    index=frame
    if(!sheet.naturalWidth)return
    const w=view.width,h=view.height
    view.getContext('2d').drawImage(sheet,(index%8)*w,Math.floor(index/8)*h,w,h,0,0,w,h)
  }
  sheet.onload=()=>{
    view.width=sheet.naturalWidth/8
    view.height=sheet.naturalHeight*8/item.frames
    show(index)
  }
  sheet.onerror=()=>view.replaceWith(element('p','Frame preview unavailable. Open the GIF below.'))
  sheet.src='/frames/'+item.id+'?v='+item.revision
  stage.append(view)
  return show
}

function motionPlayer(item,stage){
  const show=sheetView(item,stage)
  const controls=element('div','','scrub')
  const toggle=element('button','Ⅱ Pause')
  const slider=element('input')
  slider.type='range'
  slider.min=1
  slider.max=item.frames
  slider.setAttribute('aria-label','Animation frame')
  const count=element('output')
  const gif=element('a','GIF ↗')
  gif.href=item.url
  gif.target='_blank'
  gif.rel='noopener'
  controls.append(toggle,slider,count,gif)
  stage.append(controls)
  let playing=true,start=performance.now(),frame=-1,handle
  function render(i){
    if(i===frame)return
    frame=i
    slider.value=i+1
    count.textContent=(i+1)+' / '+item.frames
    show(i)
  }
  function tick(){
    render(Math.floor((performance.now()-start)/40)%item.frames)
    handle=requestAnimationFrame(tick)
  }
  function pause(){
    cancelAnimationFrame(handle)
    playing=false
    toggle.textContent='▶ Play'
  }
  slider.oninput=()=>{pause();render(+slider.value-1)}
  slider.onkeydown=e=>{
    if(!['ArrowLeft','ArrowRight'].includes(e.key))return
    e.preventDefault()
    pause()
    render((frame+(e.key==='ArrowRight'?1:-1)+item.frames)%item.frames)
  }
  toggle.onclick=()=>{
    if(playing)return pause()
    toggle.textContent='Ⅱ Pause'
    playing=true
    start=performance.now()-frame*40
    tick()
  }
  stopPlayer=pause
  tick()
}

function step(n) {
  const subset=rows()
  if(!subset.length) return
  const i=subset.indexOf(current)
  select(subset[i<0?0:(i+n+subset.length)%subset.length])
}
async function save(state) {
  if(busy) return
  const note=$('notes').value
  if(state==='changes' && !note.trim()) {
    $('message').textContent='Add a revision note first.'
    $('notes').focus()
    return
  }
  busy=true
  $('batch').disabled=true
  $('message').textContent='Saving…'
  $('notes').readOnly=true
  try {
    const entry=await request('review',{id:current.id,revision:current.revision,state,note,updated:decision(current).updated})
    feedback[current.id]??={}
    feedback[current.id][current.revision]=entry
    drafts.delete(current.id)
    $('message').textContent='Saved locally ✓'
    refresh()
  } catch(e) { $('message').textContent=e.message }
  finally {busy=false;$('batch').disabled=false;$('notes').readOnly=false}
}
// Match the default 1.05 s fuse in alerts.gd, checked in alerts_tests.gd.
async function countdown(decode){
  const [tick,urgent,boom]=await Promise.all(['fuse','urgent','boom'].map(id=>decode(allItems.find(i=>i.id===id))))
  const rate=context.sampleRate
  const buffer=context.createBuffer(1,Math.round(1.05*rate)+boom.length,rate)
  const pcm=buffer.getChannelData(0)
  for(const ms of [100,350,600,700,800,900,1000,1050]){
    const cue=ms===1050?boom:ms>=600?urgent:tick
    pcm.set(cue.getChannelData(0),Math.round(ms*rate/1000))
  }
  return buffer
}
function audioPlayer(item,stage) {
  let audio, gain, source, started, offset=0, frame, closed=false
  const finish=item.id==='victory'
  const animate=finish && sheetView(allItems.find(i=>i.id==='podium'),stage)
  const fuse=['fuse','urgent'].includes(item.id)
  const song=allItems.find(x=>x.id===item.song)
  let backing, backingGain, songBuffer
  const panel=element('div','','audio')
  const info=element('div','','audioinfo')
  const time=element('span','Loading…')
  info.append(element('span',finish?'VICTORY THEME':song?'AMBIENT LOOP':item.group==='Music'?'FULL TRACK':'ONE SHOT'),time)
  const wave=element('canvas')
  wave.width=960
  wave.height=248
  wave.tabIndex=0
  wave.setAttribute('role','slider')
  wave.setAttribute('aria-label','Playback position')
  wave.setAttribute('aria-valuemin',0)
  wave.setAttribute('aria-valuemax',100)
  const play=element('button','▶ Play')
  play.disabled=true
  const level=element('input')
  level.type='range'
  level.value=volume*100
  level.oninput=()=>{volume=+level.value/100;localStorage.setItem('previewVolume',volume);if(gain)gain.gain.value=volume}
  const label=element('label','Volume')
  label.append(level)
  const transport=element('div','','transport')
  transport.append(play,label)
  panel.append(info,wave,transport)
  const mix=element('input')
  if(song || fuse) {
    mix.type='checkbox'
    mix.disabled=true
    const option=element('label',fuse?'Full countdown + explosion':'With '+song.title,'mix')
    option.prepend(mix)
    panel.append(option)
    mix.onchange=()=>{
      if(backingGain)backingGain.gain.setTargetAtTime(mix.checked?42/48:0,context.currentTime,.015)
    }
  }
  stage.append(panel)
  const ctx=wave.getContext('2d')
  const peaks=[]
  const format=t=>audio.duration<2?Math.round(t*1000)+' ms':Math.floor(t/60)+':'+String(Math.floor(t%60)).padStart(2,'0')
  function position(){
    if(!source)return offset
    const elapsed=context.currentTime-started
    return song ? elapsed%audio.duration : Math.min(audio.duration,elapsed)
  }
  function draw() {
    const pos=position()
    if(animate)animate(Math.min(79,Math.floor(pos*25)))
    const progress=pos/audio.duration
    time.textContent=format(pos)+' / '+format(audio.duration)
    wave.setAttribute('aria-valuenow',Math.round(progress*100))
    ctx.clearRect(0,0,wave.width,wave.height)
    peaks.forEach((v,i)=>{
      ctx.fillStyle=i/peaks.length<progress?'#6bf6cd':'#9d90df'
      ctx.fillRect(i*10,Math.round(124-v),6,Math.round(v*2))
    })
    if(source) frame=requestAnimationFrame(draw)
  }
  function stop() {
    cancelAnimationFrame(frame)
    if(source){source.onended=null;source.stop();source.disconnect();source=null}
    if(backing){backing.stop();backing.disconnect();backingGain.disconnect();backing=null;backingGain=null}
    play.textContent='▶ Play'
  }
  function start() {
    context.resume()
    source=context.createBufferSource()
    source.buffer=audio
    source.loop=!!song
    source.connect(gain)
    if(songBuffer) {
      backing=context.createBufferSource()
      backing.buffer=songBuffer
      backing.loop=true
      backingGain=context.createGain()
      backingGain.gain.value=mix.checked?42/48:0
      backing.connect(backingGain).connect(gain)
      backing.start(0,offset)
    }
    started=context.currentTime-offset
    source.onended=()=>{stop();offset=0;draw()}
    source.start(0,offset)
    play.textContent='Ⅱ Pause'
    draw()
  }
  function seek(t) {
    if(!audio)return
    const resume=!!source
    stop()
    offset=Math.max(0,Math.min(t,audio.duration-.001))
    if(resume)start()
    else draw()
  }
  play.onclick=()=>{if(source){offset=position();stop();draw()}else start()}
  wave.onclick=e=>{if(audio)seek(audio.duration*e.offsetX/wave.clientWidth)}
  wave.onkeydown=e=>{
    if(audio && ['ArrowLeft','ArrowRight'].includes(e.key)) {
      e.preventDefault()
      seek(position()+(e.key==='ArrowRight'?1:-1)*audio.duration*.05)
    }
  }
  stopPlayer=()=>{closed=true;stop();gain?.disconnect()}
  context??=new AudioContext()
  const decode=async asset=>context.decodeAudioData(await (await fetch(asset.url)).arrayBuffer())
  function setClip(buffer){
    stop()
    offset=0
    audio=buffer
    peaks.length=0
    const pcm=audio.getChannelData(0)
    for(let i=0;i<96;i++){
      let peak=0
      for(let j=Math.floor(i*pcm.length/96);j<(i+1)*pcm.length/96;j++) peak=Math.max(peak,Math.abs(pcm[j]))
      peaks.push(Math.max(2,Math.sqrt(peak)*110))
    }
    draw()
  }
  Promise.all([decode(item),song && decode(song),fuse && countdown(decode)]).then(([buffer,music,sequence])=>{
    if(closed)return
    songBuffer=music
    mix.disabled=false
    if(fuse)mix.onchange=()=>{
      info.firstChild.textContent=mix.checked?'COUNTDOWN':'ONE SHOT'
      setClip(mix.checked?sequence:buffer)
    }
    gain=context.createGain()
    gain.gain.value=volume
    gain.connect(context.destination)
    setClip(buffer)
    play.disabled=false
  }).catch(()=>{time.textContent='Could not load preview'})
}
$('notes').oninput=()=>{
  drafts.set(current.id,$('notes').value)
  $('message').textContent='Unsaved note'
}
window.addEventListener('beforeunload',event=>{
  if(drafts.size||busy){event.preventDefault();event.returnValue=true}
})
$('approve').onclick=()=>save('approved')
$('change').onclick=()=>save('changes')
$('reset').onclick=()=>save('pending')
$('save').onclick=()=>save(decision(current).state)
$('next').onclick=()=>step(1)
$('prev').onclick=()=>step(-1)
$('filter').onchange=()=>{
  if(rows().length) select(rows()[0])
  else refresh()
}
$('playtest').onclick=()=>{$('launch').hidden=!$('launch').hidden}
$('closeZoom').onclick=()=>$('zoom').close()
$('zoom').onclick=e=>{if(e.target===$('zoom'))$('zoom').close()}
let report, archivedReport, finalReport
function matchup(){
  const a=Number($('yourGun').value), b=Number($('theirGun').value)
  const draws=report.draws[a][b]
  $('result').textContent=a===b
    ? 'Same weapons · '+(8-draws)+' decisive rounds · '+draws+' draws'
    : 'Bot trials · '+report.weapons[a]+' '+report.wins[a][b]+' – '+report.wins[b][a]+' '+report.weapons[b]+' · '+draws+' draws'
}
function configurePreview(data,latest){
  archivedReport=data
  finalReport=latest
  report=latest
  for(const id of ['yourGun','theirGun']){
    report.weapons.forEach((name,i)=>$(id).add(new Option(name,i)))
    $(id).onchange=matchup
  }
  $('yourGun').value='14'
  $('theirGun').value='15'
  $('flip').onclick=()=>{
    const old=$('yourGun').value
    $('yourGun').value=$('theirGun').value
    $('theirGun').value=old
    matchup()
  }
  document.title='Fuse Cats · Phase 5 review'
  document.querySelector('h1').textContent='Phase 5 · Weapon review'
}
function renderBalance(batch){
  report=batch==='7'?finalReport:archivedReport
  matchup()
  $('balance').replaceChildren()
  const label=batch==='7'?'Batch 6 → final':'Batch 5 · archived'
  $('method').textContent=label+' · '+report.duels.toLocaleString('en-US')+' seeded duels per build in Claw Lab and Sunset Relay. '+report.timeouts+' timeouts. Median '+(report.medianTicks/120).toFixed(2)+' s. Both seat orders, with pickups enabled. Wins below exclude mirrors and include weapon swaps. Each starter has 272 trials.'
  report.weapons.forEach((name,i)=>{
    const row=element('tr','')
    row.append(element('td',name),element('td',report.baseline[i]),element('td',report.totals[i]))
    $('balance').append(row)
  })
}
function configureBatches(){
  $('batch').replaceChildren(new Option('Batch 7 · Final review','7'), new Option('Batch 6 · Cat tricks','6'), new Option('Batch 5 · Matchups','5'), new Option('Batch 4 · Arena hazards','4'), new Option('Batch 3 · Stolen gear','3'), new Option('Batch 2 · Escapes','2'), new Option('Batch 1 · Return fire','1'))
}
function practiceModes(batch){
  $('duel').hidden=!['5','7'].includes(batch)
  if(!$('duel').hidden)renderBalance(batch)
  $('launchStatus').textContent=''
  const drills={
    7:[['tour','Weapon tour'],['gravity','Gravity practice'],['tuna','Tuna practice'],['rocket','Rocket practice']],
    6:[['catch','Perfect catch'],['stomp','Head stomp'],['flop','Playing dead'],['lift','Lift practice'],['magnet','Magnet practice']],
    5:[['magnet','Magnet practice'],['tuna','Tuna practice'],['bubble','Bubble practice']],
    1:[['blade','Blade practice'],['lid','Lid practice']],
    2:[['rocket','Rocket practice'],['ball','Ball practice']],
    4:[['tuna','Tuna practice'],['bubble','Bubble practice'],['magnet','Magnet practice'],['gravity','Gravity practice']],
    3:[['magnet','Magnet practice'],['gravity','Gravity practice'],['ball','Charged ball']]
  }
  const tips={
    7:'Choose Weapon tour for all 18 weapons and one bot of each level. Try a custom duel below or switch Rules → Game set in the lobby to compare the original weapons.',
    6:'Catch with E or pad X, return with X or pad B. Jump straight up and hold Down to stomp. Hold Down + Meow (S + Z or Down + Y) to flop. Step right off the lift stripes. Press G to tune each trick.',
    5:'Pick any two starting weapons. Both reset after a KO in Claw Lab. Walk close to steal with the magnet.',
    1:'Tap E or controller X as the pink blade comes back. Face the shooter to block with the lid.',
    2:'Jump, then press Down + Fire (S + F) in midair for a boost. The partner bats every second shot within reach.',
    4:'Jump just before the floor flashes. Tap Jump three times to escape a bubble (W or controller A). Wait for the partner to fire back.',
    3:'Approach to steal, then fire the stolen gun. Hold to gather shots with the cannon or aim a longer ball throw. Release to launch.'
  }
  $('launch').querySelector('p').textContent='Join with Space or controller A. Fire with F or RT. '+tips[batch]+' Close the game before switching modes.'
  const modes=drills[batch]
  modes.push(['match','Three bots'],['lobby','Lobby'])
  $('launch').querySelector('.launchers').replaceChildren(...modes.map(([mode,label])=>{
    const button=element('button',label+' ↗')
    button.dataset.mode=mode
    return button
  }))
}
$('launch').onclick=async event=>{
  const launch=event.target.closest('[data-mode]')
  if(!launch)return
  const payload={mode:launch.dataset.mode}
  if(payload.mode==='duel')payload.pair=[Number($('yourGun').value),Number($('theirGun').value)]
  try{$('launchStatus').textContent=(await request('play',payload)).message}
  catch(e){$('launchStatus').textContent=e.message}
}
function loadBatch(){
  const batch=$('batch').value
  if(phase===5)practiceModes(batch)
  items=allItems.filter(item=>!batch || item.batches.includes(Number(batch)))
  $('filter').value=''
  const first=items.find(i=>decision(i).state==='pending')||items[0]
  group=first.group
  document.querySelector('main').hidden=false
  select(first)
}
request('review').then(data=>{
  phase=data.phase||4
  if(phase===5){
    configurePreview(data.report,data.finalReport)
    configureBatches()
  }
  allItems=data.items
  feedback=data.feedback
  $('batch').disabled=false
  $('batch').onchange=loadBatch
  loadBatch()
}).catch(e=>{$('error').textContent='Cannot load review. '+e.message})
