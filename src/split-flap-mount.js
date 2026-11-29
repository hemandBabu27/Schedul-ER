import SplitFlapText from '../SplitFlapText.js';

const stylesheet = document.createElement('link');
stylesheet.rel = 'stylesheet';
stylesheet.href = '/SplitFlapText.css';
document.head.append(stylesheet);

const target = document.getElementById('siteBrandName');
if (target) {
  const logo = SplitFlapText({
    words: ['schedul-er'],
    flipDuration: 0.12,
    stagger: 0.06,
    cycleDelay: 2400,
    charset: 'abcdefghijklmnopqrstuvwxyz0123456789-',
    flipsPerChar: 8,
    order: 'left',
    align: 'left',
    tileStyle: 'board',
    tileColor: '#f3f4f6',
    textColor: '#374151',
    glare: 0,
    depth: 0.5,
    tileRadius: 8,
    gap: 6,
    fontSize: 52,
    loop: true,
    padTo: 10,
    intro: true
  });
  target.replaceChildren(logo.element);
}
