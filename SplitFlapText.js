const CHARSET = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
const sleep = ms => new Promise(resolve => setTimeout(resolve, ms));

export default function SplitFlapText({
  words = ['LAUNCH READY', 'SYNC ONLINE', 'SIGNAL LIVE'],
  flipDuration = 0.12,
  stagger = 0.06,
  cycleDelay = 2400,
  charset = 'alphanumeric',
  flipsPerChar = 8,
  order = 'left',
  align = 'left',
  tileStyle = 'board',
  tileColor = '#111827',
  textColor = '#f8fafc',
  glare = 0,
  depth = 0.5,
  tileRadius = 8,
  gap = 6,
  fontSize = 52,
  loop = true,
  padTo = 12,
  intro = true
} = {}) {
  const root = document.createElement('span');
  root.className = 'split-flap-text';
  root.setAttribute('role', 'img');
  root.setAttribute('aria-label', 'schedul-er');
  Object.assign(root.style, {
    '--split-flap-tile-color': tileColor,
    '--split-flap-text-color': textColor,
    '--split-flap-radius': typeof tileRadius === 'number' ? tileRadius + 'px' : tileRadius,
    '--split-flap-gap': typeof gap === 'number' ? gap + 'px' : gap,
    '--split-flap-font-size': typeof fontSize === 'number' ? fontSize + 'px' : fontSize,
    '--split-flap-flip-duration': Math.max(.04, flipDuration) + 's'
  });
  const phrases = words.map(w => String(w).slice(0, Math.max(padTo, ...words.map(x => String(x).length))));
  const width = Math.max(padTo, ...phrases.map(x => x.length));
  const normalize = phrase => {
    const value = phrase.slice(0, width);
    if (align === 'right') return value.padStart(width, ' ');
    if (align === 'center') return value.padStart(value.length + Math.floor((width-value.length)/2), ' ').padEnd(width, ' ');
    return value.padEnd(width, ' ');
  };
  const targets = phrases.map(normalize);
  const tiles = [];
  const screenReader = document.createElement('span');
  screenReader.className = 'split-flap-text__sr';
  screenReader.textContent = 'schedul-er';
  root.append(screenReader);
  for (let i=0;i<width;i++) {
    const tile = document.createElement('span');
    tile.className = 'split-flap-text__tile';
    tile.innerHTML = '<span class="split-flap-text__half split-flap-text__half--top"><span class="split-flap-text__char"></span></span><span class="split-flap-text__half split-flap-text__half--bottom"><span class="split-flap-text__char"></span></span>';
    root.append(tile);
    tiles.push(tile);
  }
  const chars = charset === 'alpha' ? 'ABCDEFGHIJKLMNOPQRSTUVWXYZ' : charset === 'numeric' ? '0123456789' : charset === 'alphanumeric' ? CHARSET : charset;
  const reduced = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  const setTile = (tile, value) => {
    tile.querySelector('.split-flap-text__half--top .split-flap-text__char').textContent = value;
    tile.querySelector('.split-flap-text__half--bottom .split-flap-text__char').textContent = value;
  };
  let current = intro ? ' '.repeat(width) : targets[0];
  tiles.forEach((tile,i)=>setTile(tile,current[i]));
  const flip = async (target, index) => {
    const jobs = [];
    for(let i=0;i<width;i++) {
      if(current[i] === target[i]) continue;
      let delayIndex = order === 'right' ? width-1-i : order === 'center' ? Math.floor(Math.abs(i-(width-1)/2)) : i;
      jobs.push((async()=>{
        await sleep(delayIndex * stagger * 1000);
        const tile=tiles[i], top=tile.querySelector('.split-flap-text__half--top .split-flap-text__char'), bottom=tile.querySelector('.split-flap-text__half--bottom .split-flap-text__char');
        const sequence = Array.from({length:flipsPerChar},()=>chars[Math.floor(Math.random()*chars.length)]).concat(target[i]);
        for(const ch of sequence) {
          if(reduced) { setTile(tile,target[i]); break; }
          top.textContent=ch; bottom.textContent=current[i];
          tile.classList.add('is-flipping');
          const front = document.createElement('span');
          front.className = 'split-flap-text__flap split-flap-text__flap--front';
          const frontChar = document.createElement('span');
          frontChar.className = 'split-flap-text__char';
          frontChar.textContent = current[i];
          front.append(frontChar);
          const back = document.createElement('span');
          back.className = 'split-flap-text__flap split-flap-text__flap--back';
          const backChar = document.createElement('span');
          backChar.className = 'split-flap-text__char';
          backChar.textContent = ch;
          back.append(backChar);
          tile.append(front, back);
          await sleep(flipDuration*1000);
          front.remove(); back.remove();
          setTile(tile,ch);
        }
        tile.classList.remove('is-flipping');
      })());
    }
    await Promise.all(jobs);
    current=target;
  };
  let stopped=false;
  (async()=>{
    let i=0;
    if(intro) await flip(targets[0],0);
    while(!stopped && targets.length>1) {
      await sleep(cycleDelay);
      if(stopped) break;
      i++;
      if(i>=targets.length) { if(!loop) break; i=0; }
      await flip(targets[i],i);
    }
  })();
  return { element: root, destroy(){stopped=true;} };
}
