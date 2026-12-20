const $ = s => document.querySelector(s);
const names = ["Big Break","Night Market","Live Wire","Paper Ronin","Moonwalk","Foundry","Hot Streak","Box Royalty"];
const goals = ["Starter","Starter","10 min + 50 attacks · Deep & Nap","25 min + 3 melee KOs · Tiny & Groom","45 min + 10 wall jumps","60 min + 10 steals · Robotic & Flex","90 min + 5 match wins","120 min + 15 matches · Dramatic & Breakdance"];
const image = new Image(), frames = [], slider = $("input");
let selected = 0, index = 0, playing = !matchMedia("(prefers-reduced-motion: reduce)").matches;
function draw(canvas,x,y) {
  canvas.getContext("2d").drawImage(image, index%8*320+x, Math.floor(index/8)*180+y, canvas.width,60,0,0,canvas.width,60);
}
function paint(){
  frames.forEach((c,i)=>draw(c,i%4*80,Math.floor(i/4)*60));
  draw($("#detail canvas"),selected%4*80,Math.floor(selected/4)*60);
  draw($("#track"),0,120);
  slider.value=index;
  $("#time").textContent=(index/20).toFixed(2)+" S / 4.00 S";
}
function select(i){
  selected=i;
  frames.forEach((c,j)=>c.parentElement.setAttribute("aria-pressed",j===i));
  $("#name").textContent=names[i];
  $("#goal").textContent=goals[i];
  paint();
}
function pause(value){
  playing=!value;
  $("#pause").textContent=playing?"Pause motion":"Play motion";
}
async function post(url,data){
  const res=await fetch(url,{method:"POST",headers:{"Content-Type":"application/json","X-Review":"phase6"},body:JSON.stringify(data)});
  const body=await res.json();
  if(!res.ok) throw Error(body.error);
  return body;
}
$("#listen").onclick=()=>{
  const sound = $("#unlock");
  sound.currentTime=0;
  sound.play().catch(e=>{$("output").textContent=e.message;});
};
async function start(){
  const data=await (await fetch("/api/review")).json();
  const item=data.items[0];
  let record=data.feedback.wardrobe?.[item.revision];
  image.src=item.url;
  await image.decode();
  names.forEach((name,i)=>{
    const card=document.createElement("button"), canvas=document.createElement("canvas");
    canvas.width=80; canvas.height=60;
    frames.push(canvas);
    card.append(canvas,name);
    card.onclick=()=>select(i);
    $("#cards").append(card);
  });
  select(0); pause(!playing);
  $("#pause").onclick=()=>pause(playing);
  slider.oninput=()=>{pause(true); index=+slider.value; paint();};
  setInterval(()=>{if(playing){index=(index+1)%80; paint();}},50);
  $("textarea").value=record?.note||"";
  const report=()=>{$("output").textContent=record?"Saved · "+record.state:"";};
  report();
  for(const id of ["approve","changes"]){
    $("#"+id).onclick=async()=>{
      try{
        record=await post("/api/review",{id:item.id,revision:item.revision,state:id==="approve"?"approved":"changes",note:$("textarea").value,updated:record?.updated});
        report();
      }catch(e){$("output").textContent=e.message;}
    };
  }
  for(const b of document.querySelectorAll("[data-mode]")){
    b.onclick=async()=>{try{alert((await post("/api/play",{mode:b.dataset.mode})).message);}catch(e){alert(e.message);}};
  }
}
start().catch(e=>{$("output").textContent=e.message;});
