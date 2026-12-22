import "./admin.css";
import AdminAuthProvider from "./AdminAuthProvider";

export const metadata = {
  title: "Admin Panel | Street Zaika",
  description: "Admin panel for managing Street Zaika vendors and cities",
  robots: { index: false, follow: false },
};

export default function AdminLayout({ children }) {
  return <AdminAuthProvider>{children}</AdminAuthProvider>;
}
