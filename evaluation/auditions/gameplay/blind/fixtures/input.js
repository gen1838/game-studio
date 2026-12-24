// Shared input. Owner: technical lead.
// Browser events are pushed as they arrive. The simulation drains them once per tick.
export function createInput() {
  const queue = [];
  let held = false;
  return {
    push(type) { queue.push(type); },          // 'down' | 'up' | 'feint'
    drain() {
      const edges = queue.splice(0);
      for (const e of edges) {
        if (e === 'down') held = true;
        if (e === 'up') held = false;
      }
      return { held, edges };                  // held is the state after all edges
    },
  };
}
