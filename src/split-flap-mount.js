import SplitFlapText from '../SplitFlapText.js';

const stylesheet = document.createElement('link');
stylesheet.rel = 'stylesheet';
stylesheet.href = '/SplitFlapText.css';
document.head.append(stylesheet);

const target = document.getElementById('siteBrandName');
if (target) {
  const logo = SplitFlapText({
    words: ['LAUNCH READY', 'SYNC ONLINE', 'SIGNAL LIVE'],
    flipDuration: 0.12,
    stagger: 0.06,
    cycleDelay: 2400,
    charset: 'alphanumeric',
    flipsPerChar: 8,
    order: 'left',
    align: 'left',
    tileStyle: 'board',
    tileColor: '#111827',
    textColor: '#f8fafc',
    glare: 0,
    depth: 0.5,
    tileRadius: 8,
    gap: 6,
    fontSize: 52,
    loop: true,
    padTo: 12,
    intro: true
  });
  target.replaceChildren(logo.element);
}
