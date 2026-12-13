import { cleanup, fireEvent, render, screen } from "@testing-library/react";
import { afterEach, expect, it, vi } from "vitest";
import { FinanceModule } from "@/components/crm/FinanceModule";

const contracts = [
  {
    id: "test",
    number: "TEST-001",
    amount: 850,
    client_type: "PF",
    status: "assinado",
    contract_date: "2026-12-01",
    lead_id: "test",
    created_at: "2026-12-01",
  },
];
vi.mock("@tanstack/react-query", () => ({
  useQuery: () => ({ data: contracts, error: null, isLoading: false }),
}));
vi.mock("@/components/crm/shared", async (importOriginal) => ({
  ...(await importOriginal<typeof import("@/components/crm/shared")>()),
  useLeads: () => ({ data: [] }),
}));
afterEach(() => {
  cleanup();
  vi.useRealTimers();
});

it("updates this-month contracts after the month changes on a render", () => {
  vi.useFakeTimers();
  vi.setSystemTime(new Date(2026, 11, 31, 12));
  const view = render(<FinanceModule />);
  fireEvent.change(screen.getByRole("combobox", { name: "Período financeiro" }), {
    target: { value: "mes" },
  });
  expect(screen.getByText(/TEST-001/)).toBeInTheDocument();
  vi.setSystemTime(new Date(2027, 0, 1, 12));
  view.rerender(<FinanceModule />);
  expect(screen.getByText("Nenhum contrato neste período.")).toBeInTheDocument();
});
