import { modifier } from 'ember-modifier';

interface Signature {
  Element: HTMLElement;
  Args: { Named: { enabled: boolean } };
}

/**
 * A press on a control in the title bar, such as the close button,
 * is a click on that control, not the start of a drag.
 */
const CONTROLS = 'a, button, input, select, textarea, [tabindex]';

/**
 * When the dialog is bigger than the viewport, `low` is above `high`.
 * The top-left corner then wins, so that the title bar stays on screen.
 */
function clamp(value: number, low: number, high: number) {
  return Math.max(low, Math.min(value, high));
}

/**
 * Moves the `<dialog>` that holds the element when a pointer drags the element.
 *
 * The move is a `translate`, so the browser keeps the dialog centered
 * and the offset only shifts it from there.
 * Closing the dialog removes the offset: the next open starts centered.
 */
export const dragDialog = modifier<Signature>((handle, _, { enabled }) => {
  const dialog = handle.closest('dialog');

  if (!enabled || !dialog) return;

  let x = 0;
  let y = 0;
  let drag:
    | {
        pointerId: number;
        startX: number;
        startY: number;
        originX: number;
        originY: number;
        minX: number;
        maxX: number;
        minY: number;
        maxY: number;
      }
    | undefined;

  const place = () => {
    dialog.style.translate = x === 0 && y === 0 ? '' : `${x}px ${y}px`;
  };

  const start = (event: PointerEvent) => {
    if (event.button !== 0) return;
    if ((event.target as Element).closest(CONTROLS)) return;

    /**
     * The limits are measured once per drag.
     * The rect already has the current offset in it.
     */
    const rect = dialog.getBoundingClientRect();
    const width = document.documentElement.clientWidth;
    const height = document.documentElement.clientHeight;

    drag = {
      pointerId: event.pointerId,
      startX: event.clientX,
      startY: event.clientY,
      originX: x,
      originY: y,
      minX: x - rect.left,
      maxX: x + width - rect.right,
      minY: y - rect.top,
      maxY: y + height - rect.bottom,
    };

    /**
     * No text selection while the pointer moves.
     */
    event.preventDefault();
    handle.setPointerCapture(event.pointerId);
    dialog.setAttribute('data-dragging', '');
  };

  const move = (event: PointerEvent) => {
    if (!drag || event.pointerId !== drag.pointerId) return;

    x = clamp(drag.originX + event.clientX - drag.startX, drag.minX, drag.maxX);
    y = clamp(drag.originY + event.clientY - drag.startY, drag.minY, drag.maxY);
    place();
  };

  const end = (event: PointerEvent) => {
    if (!drag || event.pointerId !== drag.pointerId) return;

    if (handle.hasPointerCapture(event.pointerId)) {
      handle.releasePointerCapture(event.pointerId);
    }

    drag = undefined;
    dialog.removeAttribute('data-dragging');
  };

  const recenter = () => {
    drag = undefined;
    x = 0;
    y = 0;
    place();
    dialog.removeAttribute('data-dragging');
  };

  handle.addEventListener('pointerdown', start);
  handle.addEventListener('pointermove', move);
  handle.addEventListener('pointerup', end);
  handle.addEventListener('pointercancel', end);
  dialog.addEventListener('close', recenter);

  return () => {
    handle.removeEventListener('pointerdown', start);
    handle.removeEventListener('pointermove', move);
    handle.removeEventListener('pointerup', end);
    handle.removeEventListener('pointercancel', end);
    dialog.removeEventListener('close', recenter);
    recenter();
  };
});
