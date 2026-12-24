// Your place. This stub only shows the interface: it paints a flat backdrop and the ground.
import { routeY } from './engine.js';
export function createPlace({ level, width, height, makeCanvas }) {
  // Bake what you like here. It runs once for each level file and screen size.
  return {
    drawBack(ctx, view) {              // everything behind the courier
      ctx.fillStyle = '#8a8f94'; ctx.fillRect(0, 0, view.width, view.height);
      ctx.fillStyle = '#4a4540'; ctx.beginPath(); ctx.moveTo(0, view.height);
      const left = view.camX - view.width / 2 / view.scale, right = view.camX + view.width / 2 / view.scale;
      for (let x = left; x <= right + 10; x += 10) ctx.lineTo(view.x(x), view.y(routeY(level, x)));
      ctx.lineTo(view.width, view.height); ctx.fill();
    },
    drawFront(ctx, view) {},           // anything nearer than the courier (optional)
  };
}
