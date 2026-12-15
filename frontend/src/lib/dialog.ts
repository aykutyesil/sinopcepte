// Tarayıcının kendi confirm/alert pencereleri yerine sitenin küçük penceresi (DialogHost gösterir).
export interface DialogRequest {
  id: number;
  kind: "confirm" | "alert";
  message: string;
  title?: string;
  confirmLabel: string;
  cancelLabel: string;
  danger: boolean;
  resolve: (ok: boolean) => void;
}

type Listener = (r: DialogRequest) => void;
let listener: Listener | null = null;
let seq = 0;

export function onDialogRequest(l: Listener | null) {
  listener = l;
}

function open(kind: DialogRequest["kind"], message: string, o: Partial<Omit<DialogRequest, "id" | "kind" | "message" | "resolve">>) {
  return new Promise<boolean>((resolve) => {
    const req: DialogRequest = {
      id: ++seq,
      kind,
      message,
      title: o.title,
      confirmLabel: o.confirmLabel ?? (kind === "alert" ? "Tamam" : "Evet"),
      cancelLabel: o.cancelLabel ?? "Vazgeç",
      danger: o.danger ?? false,
      resolve,
    };
    // Pencere yüklenmemişse (çok erken çağrı) tarayıcınınkine düş.
    if (!listener) resolve(kind === "alert" ? (window.alert(message), true) : window.confirm(message));
    else listener(req);
  });
}

/** "Emin misin?" penceresi. Onaylanırsa true. */
export function askConfirm(message: string, o: { title?: string; confirmLabel?: string; cancelLabel?: string; danger?: boolean } = {}) {
  return open("confirm", message, o);
}

/** Bilgi penceresi; kapatılınca çözülür. */
export function showAlert(message: string, o: { title?: string } = {}) {
  return open("alert", message, o).then(() => undefined);
}
