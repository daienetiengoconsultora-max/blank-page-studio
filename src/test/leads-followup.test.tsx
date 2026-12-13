import { cleanup, render, screen } from "@testing-library/react";
import { afterEach, expect, it, vi } from "vitest";
import { LeadsModule } from "@/components/crm/LeadsModule";

const leads = [
  {
    id: "test",
    full_name: "Cliente de teste",
    phone: "",
    email: null,
    cpf_cnpj: null,
    source: "Site",
    status: "novo",
    last_contact_at: "2026-12-10T12:00:00Z",
    client_type: "PF",
    created_at: "2026-12-10T12:00:00Z",
  },
];
vi.mock("@tanstack/react-query", () => ({
  useQueryClient: () => ({}),
  useQuery: () => ({ data: [] }),
}));
vi.mock("@/components/crm/shared", async (importOriginal) => ({
  ...(await importOriginal<typeof import("@/components/crm/shared")>()),
  useLeads: () => ({ data: leads, error: null, isLoading: false }),
}));
afterEach(() => {
  cleanup();
  vi.useRealTimers();
});

it("updates follow-up counts when a contact reaches three days on a render", () => {
  vi.useFakeTimers();
  vi.setSystemTime(new Date("2026-12-13T11:59:00Z"));
  const view = render(<LeadsModule userId="test" />);
  expect(screen.queryByRole("button", { name: /^Follow-up \(1\)$/ })).not.toBeInTheDocument();
  vi.setSystemTime(new Date("2026-12-13T12:01:00Z"));
  view.rerender(<LeadsModule userId="test" />);
  expect(screen.getByRole("button", { name: /^Follow-up \(1\)$/ })).toBeInTheDocument();
});
