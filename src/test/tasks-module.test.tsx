import { cleanup, fireEvent, render, screen } from "@testing-library/react";
import { afterEach, expect, it, vi } from "vitest";
import { TasksModule } from "@/components/crm/TasksModule";

const task = {
  id: "task-test",
  lead_id: "lead-test",
  owner_id: "owner-test",
  activity_type: "tarefa",
  description: "Retornar contato",
  due_at: "2026-12-13T15:00:00Z",
  created_at: "2026-12-13T12:00:00Z",
};

vi.mock("@tanstack/react-query", () => ({
  useQueryClient: () => ({ invalidateQueries: vi.fn() }),
  useQuery: () => ({ data: [task], error: null, isLoading: false }),
}));
vi.mock("@/components/crm/shared", async (importOriginal) => ({
  ...(await importOriginal<typeof import("@/components/crm/shared")>()),
  useLeads: () => ({ data: [] }),
}));

afterEach(() => {
  cleanup();
  vi.useRealTimers();
});

it("refreshes overdue tasks on a render after the deadline passes", () => {
  vi.useFakeTimers();
  vi.setSystemTime(new Date("2026-12-13T14:59:00Z"));
  const view = render(<TasksModule userId="owner-test" />);
  fireEvent.click(screen.getByRole("button", { name: /^Atrasadas$/ }));
  expect(screen.queryByText("Retornar contato", { exact: true })).not.toBeInTheDocument();
  vi.setSystemTime(new Date("2026-12-13T15:01:00Z"));
  view.rerender(<TasksModule userId="owner-test" />);
  expect(screen.getByText("Retornar contato", { exact: true })).toBeInTheDocument();
});
