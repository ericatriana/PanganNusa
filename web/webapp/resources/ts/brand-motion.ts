/** Preserve the V3 forest arc, mapping its shape to the viewport's scroll position. */
export function initBrandMotion(){
 const section=document.querySelector<HTMLElement>('.fluid-section');
 const landscape=section?.querySelector<HTMLElement>('.flow-landscape');
 if(!section||!landscape)return;
 const reduce=matchMedia('(prefers-reduced-motion: reduce)');
 const clamp=(n:number)=>Math.min(1,Math.max(0,n));
 let frame=0;
 function render(){
  frame=0;
  const rect=section!.getBoundingClientRect();
  // Start as the arc enters the viewport; finish when its top reaches the header.
  const p=reduce.matches?1:clamp((window.innerHeight-rect.top)/Math.max(1,window.innerHeight*.92));
  const ease=p*p*(3-2*p);
  const pct=(n:number)=>n.toFixed(3)+'%';
  landscape!.style.setProperty('--flow-x',pct(46+8*ease));
  landscape!.style.setProperty('--flow-y',pct(115-13*ease));
  landscape!.style.setProperty('--flow-rx',pct(75+14*ease));
  landscape!.style.setProperty('--flow-ry',pct(70+30*ease));
 }
 function schedule(){if(!frame)frame=requestAnimationFrame(render);}
 landscape.classList.add('is-scroll-linked');
 window.addEventListener('scroll',schedule,{passive:true});
 window.addEventListener('resize',schedule,{passive:true});
 reduce.addEventListener('change',schedule);
 new ResizeObserver(schedule).observe(section);
 render();
}
