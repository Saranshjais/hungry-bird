"use client";

import { useCallback, useEffect, useState } from "react";
import Link from "next/link";
import { Crown, KeyRound, Lock, Pencil, Save, Send, Server, Trash2 } from "lucide-react";
import { adminFetch } from "../lib/api";
import { useAdmin, useCanRead } from "../lib/hooks";
import { useToast } from "./Toast";
import Modal, { useConfirm } from "./Modal";
import { ErrorBanner, Field, Spinner } from "./ui";
import { ServiceStatus } from "./Premium";

const ROWS = [
  { name: "razorpay", service: "payments_available", label: "Payments (Razorpay)", help: "Needed to sell Premium.", test: "Test keys" },
  { name: "smtp", service: "email_available", label: "Email (SMTP)", help: "Sends sign-up verification and password-reset codes.", test: "Send test email" },
];

const SECURITY_OPTIONS = [
  { value: "starttls", label: "STARTTLS (port 587)" },
  { value: "ssl", label: "SSL (port 465)" },
  { value: "none", label: "None (not encrypted)" },
];

/** A credential input: always masked, never pre-filled with the saved value. */
function SecretInput({ saved, ...props }) {
  return (
    <input
      className="admin-input"
      type="password"
      autoComplete="new-password"
      spellCheck={false}
      maxLength={255}
      placeholder={saved ? "•••••••• saved - leave empty to keep" : ""}
      {...props}
    />
  );
}

function IntegrationModal({ row, item, onClose, onSaved }) {
  const toast = useToast();
  const isRazorpay = row.name === "razorpay";
  const [form, setForm] = useState(() =>
    isRazorpay
      ? { key_id: "", key_secret: "", webhook_secret: "" }
      : {
          host: item.fields.host || "",
          port: item.fields.port ? String(item.fields.port) : "",
          username: item.fields.username || "",
          password: "",
          from: item.fields.from || "",
          security: item.fields.security || "starttls",
        }
  );
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState(null);
  const bind = (key) => ({ value: form[key], disabled: saving, "aria-label": key.replace("_", " "), onChange: (e) => setForm((f) => ({ ...f, [key]: e.target.value })) });

  const submit = async (e) => {
    e.preventDefault();
    setSaving(true);
    setError(null);
    try {
      const res = await adminFetch(`/integrations/${row.name}`, { method: "PUT", body: form });
      toast.success(res.message);
      onSaved(res);
      onClose();
    } catch (err) {
      setError(err.message);
      setSaving(false);
    }
  };

  return (
    <Modal
      open
      onClose={onClose}
      busy={saving}
      title={row.label}
      subtitle="Saved secrets are stored encrypted and are never shown again."
      footer={
        <>
          <button type="button" className="admin-btn" onClick={onClose} disabled={saving}>
            Cancel
          </button>
          <button type="submit" form="integration-form" className="admin-btn admin-btn-brand" disabled={saving}>
            {saving ? <Spinner small /> : <Save size={15} />} {saving ? "Saving..." : "Save"}
          </button>
        </>
      }
    >
      <form id="integration-form" onSubmit={submit} noValidate autoComplete="off">
        {error && (
          <div className="text-sm text-rose-600 font-medium mb-3" role="alert">
            {error}
          </div>
        )}
        <div className="admin-form-grid">
          {isRazorpay ? (
            <>
              <Field label="Key ID" required className="span-all" hint={item.key_id_hint ? `In use: ${item.key_id_hint}` : "Starts with rzp_test_ or rzp_live_"}>
                <SecretInput saved={!!item.key_id_hint} {...bind("key_id")} />
              </Field>
              <Field label="Key secret" required className="span-all" hint="From Razorpay → Account & Settings → API keys.">
                <SecretInput saved={item.secrets.key_secret} {...bind("key_secret")} />
              </Field>
              <Field label="Webhook secret" className="span-all" hint="Recommended: activates Premium even if the app closes before payment is confirmed.">
                <SecretInput saved={item.secrets.webhook_secret} {...bind("webhook_secret")} />
              </Field>
            </>
          ) : (
            <>
              <Field label="Host" required>
                <input className="admin-input" autoComplete="off" maxLength={253} placeholder="smtp.gmail.com" {...bind("host")} />
              </Field>
              <Field label="Port" hint="Leave empty for the usual port.">
                <input className="admin-input" autoComplete="off" inputMode="numeric" maxLength={5} placeholder={{ ssl: "465", none: "25" }[form.security] || "587"} {...bind("port")} />
              </Field>
              <Field label="Username">
                <input className="admin-input" autoComplete="off" maxLength={255} {...bind("username")} />
              </Field>
              <Field label="Password" hint="For Gmail, use an app password.">
                <SecretInput saved={item.secrets.password} {...bind("password")} />
              </Field>
              <Field label="Sender" required>
                <input className="admin-input" autoComplete="off" maxLength={255} placeholder="Street Zaika <no-reply@yourdomain.com>" {...bind("from")} />
              </Field>
              <Field label="Security">
                <select className="admin-select full" {...bind("security")}>
                  {SECURITY_OPTIONS.map((o) => (
                    <option key={o.value} value={o.value}>
                      {o.label}
                    </option>
                  ))}
                </select>
              </Field>
            </>
          )}
        </div>
      </form>
    </Modal>
  );
}

/** Status of payments / email / push; Super Admins can also enter, test and remove the credentials. */
export default function IntegrationsCard({ services, onServices }) {
  const toast = useToast();
  const confirm = useConfirm();
  const { admin } = useAdmin();
  const isSuper = admin?.role === "super_admin";
  const canSeePremium = useCanRead("premium");
  const [items, setItems] = useState(null);
  const [error, setError] = useState(null);
  const [editing, setEditing] = useState(null);
  const [busy, setBusy] = useState(null); // "<name>:test" | "<name>:remove"

  const load = useCallback(async () => {
    setError(null);
    try {
      const res = await adminFetch("/integrations");
      setItems(res.integrations);
    } catch (err) {
      setError(err);
    }
  }, []);

  useEffect(() => {
    if (isSuper) load();
  }, [isSuper, load]);

  const applied = (res) => {
    setItems(res.integrations);
    onServices(res.services);
  };

  const test = async (row) => {
    setBusy(`${row.name}:test`);
    try {
      const res = await adminFetch(`/integrations/${row.name}/test`, { method: "POST" });
      toast.success(res.message);
    } catch (err) {
      toast.error(err.message);
    } finally {
      setBusy(null);
    }
  };

  const remove = async (row) => {
    const ok = await confirm({
      title: `Remove ${row.label} credentials?`,
      message:
        (row.name === "razorpay" ? "Nobody can buy Premium, and payments in progress can't be confirmed" : "Sign-up verification and password-reset emails stop") +
        " until new credentials are saved. If values are also set on Render, those are used again.",
      confirmLabel: "Remove credentials",
      danger: true,
    });
    if (!ok) return;
    setBusy(`${row.name}:remove`);
    try {
      const res = await adminFetch(`/integrations/${row.name}`, { method: "DELETE" });
      applied(res);
      toast.success(res.message);
    } catch (err) {
      toast.error(err.message);
    } finally {
      setBusy(null);
    }
  };

  return (
    <div className="admin-card !mb-0" id="integrations">
      <h3 className="admin-card-title">
        <Server size={17} className="text-neutral-500" /> Integrations
      </h3>
      <p className="text-xs text-neutral-500 mt-0 mb-3 flex items-center gap-1.5">
        <Lock size={12} className="shrink-0" />
        {isSuper ? "Credentials are stored encrypted and never shown after saving. Changes apply immediately." : "Only a Super Admin can change these credentials."}
      </p>
      {isSuper && error && <ErrorBanner message={error} onRetry={load} />}
      <div className="flex flex-col divide-y divide-neutral-100">
        {ROWS.map((row) => {
          const item = isSuper ? items?.[row.name] : undefined;
          return (
            <div key={row.name} className="py-3 first:pt-0 flex flex-wrap items-start justify-between gap-x-4 gap-y-2">
              <div className="min-w-0 flex-1" style={{ minWidth: 180 }}>
                <div className="font-semibold text-sm text-neutral-900">{row.label}</div>
                <div className="text-xs text-neutral-500 leading-relaxed">{row.help}</div>
                {item?.key_id_hint && (
                  <div className="text-xs text-neutral-600 mt-1 flex items-center gap-1.5">
                    <KeyRound size={12} /> {item.key_id_hint}
                  </div>
                )}
                {item?.fields?.host && <div className="text-xs text-neutral-600 mt-1 break-all">{item.fields.host} · {item.fields.from}</div>}
                {item?.source === "server" && <div className="text-xs text-neutral-500 mt-1">Using the values set on Render. Save here to replace them.</div>}
                {item?.source === "unreadable" && (
                  <div className="text-xs text-rose-600 font-medium mt-1">The saved credentials can&apos;t be read because the server&apos;s security key changed. Enter them again.</div>
                )}
                {row.name === "razorpay" && item?.configured && !item.secrets.webhook_secret && (
                  <div className="text-xs text-amber-700 mt-1">No webhook secret yet: a payment may not activate Premium if the app closes early.</div>
                )}
              </div>
              <div className="flex flex-col items-end gap-2">
                <ServiceStatus value={services[row.service]} okText="Configured" badText="Not configured" />
                {isSuper && item && (
                  <div className="flex flex-wrap justify-end gap-2">
                    {item.configured && (
                      <button type="button" className="admin-btn admin-btn-sm" disabled={!!busy} onClick={() => test(row)}>
                        {busy === `${row.name}:test` ? <Spinner small /> : <Send size={13} />} {row.test}
                      </button>
                    )}
                    {(item.source === "panel" || item.source === "unreadable") && (
                      <button type="button" className="admin-btn admin-btn-sm" disabled={!!busy} onClick={() => remove(row)}>
                        {busy === `${row.name}:remove` ? <Spinner small /> : <Trash2 size={13} />} Remove
                      </button>
                    )}
                    <button type="button" className="admin-btn admin-btn-sm" disabled={!!busy} onClick={() => setEditing(row)}>
                      <Pencil size={13} /> {item.configured ? "Edit" : "Set up"}
                    </button>
                  </div>
                )}
              </div>
            </div>
          );
        })}
        <div className="py-3 last:pb-0 flex flex-wrap items-start justify-between gap-x-4 gap-y-1">
          <div className="min-w-0 flex-1" style={{ minWidth: 180 }}>
            <div className="font-semibold text-sm text-neutral-900">Push notifications</div>
            {services.push_available !== true && (
              <div className="text-xs text-neutral-500 leading-relaxed">Device pushes need the app to register for push. Until then broadcasts only appear in the app&apos;s notification inbox.</div>
            )}
          </div>
          <ServiceStatus value={services.push_available} okText="Available" badText="Not available" />
        </div>
      </div>
      {canSeePremium && (
        <div className="text-xs text-neutral-500 mt-3 flex items-center gap-1.5">
          <Crown size={13} className="text-amber-600" /> Premium on/off, benefits and payment methods are managed in{" "}
          <Link href="/admin/premium" className="text-blue-600 hover:underline">
            Premium
          </Link>
          .
        </div>
      )}
      {editing && items && <IntegrationModal row={editing} item={items[editing.name]} onClose={() => setEditing(null)} onSaved={applied} />}
    </div>
  );
}
