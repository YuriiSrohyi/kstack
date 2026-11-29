# API design

For a public or network **interface**. Its callers deploy on their own schedule, so the module and its callers never change in one commit, and a caller built against last month's interface is still calling.

Uses the vocabulary in [SKILL.md](SKILL.md). The **contract** is the written part of the interface: the types and documented behaviour that callers build against. A **procedure** is one operation a caller can invoke: an RPC method, a REST endpoint, a webhook.

The project's own contract rules, in its code rules, win over the defaults here. `references/project-docs.md` at the plugin's root (`../../references/project-docs.md` from this file) says where the code rules are.

## The whole interface becomes the contract

Hyrum's Law: with enough callers, somebody depends on every observable behaviour, whatever the contract promises. Error message text, ordering, timing and undocumented quirks all count.

- **Expose on purpose.** Every observable behaviour is a commitment, so an implementation detail a caller can see is one you now maintain.
- **Plan the removal at design time.** `deprecation-and-migration` covers removing what callers depend on.
- **One version.** Extend the interface rather than fork it. Two versions of one interface multiply the maintenance and force callers to choose.

## Contract first

Define the contract before the implementation. The contract is the spec, and the implementation follows it.

```typescript
interface TaskAPI {
  // Creates a task and returns it with its server-generated fields.
  // Throws ValidationError. A retry creates a second task unless it carries an idempotency key.
  createTask(input: CreateTaskInput): Promise<Task>;

  // Returns paginated tasks matching the filters. Throws ValidationError. Safe to retry.
  listTasks(params: ListTasksParams): Promise<PaginatedResult<Task>>;

  // Returns one task, or throws NotFoundError. Safe to retry.
  getTask(id: string): Promise<Task>;

  // Partial update: only the provided fields change.
  // Throws NotFoundError or ValidationError. Safe to retry: it sets values.
  updateTask(id: string, input: UpdateTaskInput): Promise<Task>;

  // Succeeds even if already deleted, so it is safe to retry.
  deleteTask(id: string): Promise<void>;
}
```

A procedure's contract is done when it states its input type, its output type, every error a caller can get, and whether a retry is safe ([IDEMPOTENCY.md](IDEMPOTENCY.md)).

## One error strategy

Pick one error strategy and use it for every procedure. When some procedures throw, some return null and some return `{ error }`, a caller can't predict any of them.

```typescript
interface APIError {
  error: {
    code: string;        // Machine-readable: "VALIDATION_ERROR"
    message: string;     // Human-readable: "Email is required"
    details?: unknown;   // More context when it helps
  };
}
```

Callers branch on `code`. Give every failure a caller can act on its own code, so no caller has to parse `message`. An interface that already has an error strategy keeps it: a new procedure reuses the existing codes and shapes.

## Add, don't modify

Extend an interface without breaking the callers it has. Adding an optional field or a new procedure is safe. Removing a field, renaming it, changing its type or making an optional input required breaks a caller that is already deployed.

```typescript
// Good: add optional fields
interface CreateTaskInput {
  title: string;
  description?: string;
  priority?: 'low' | 'medium' | 'high';  // Added later, optional
  labels?: string[];                       // Added later, optional
}

// Bad: change a field's type, or remove a field
interface CreateTaskInput {
  title: string;
  // description: string;  // Removed: breaks existing callers
  priority: number;         // Changed from string: breaks existing callers
}
```

A rename is an addition and a removal. Add the new name, keep the old one serving, and remove the old one as its own later change, once no deployed caller reads it.

## Naming

One convention across the interface matters more than which one. An existing interface's convention wins. For a new one:

| Pattern | Convention | Example |
|---|---|---|
| REST endpoints | Plural nouns, no verbs | `GET /api/tasks`, `POST /api/tasks` |
| Query params | camelCase | `?sortBy=createdAt&pageSize=20` |
| Response fields | camelCase | `{ createdAt, updatedAt, taskId }` |
| Boolean fields | is/has/can prefix | `isComplete`, `hasAttachments` |

## REST patterns

**Resources:**

```
GET    /api/tasks              → List tasks (query params filter)
POST   /api/tasks              → Create a task
GET    /api/tasks/:id          → Get one task
PATCH  /api/tasks/:id          → Update a task (partial)
DELETE /api/tasks/:id          → Delete a task

GET    /api/tasks/:id/comments → List a task's comments (sub-resource)
POST   /api/tasks/:id/comments → Add a comment to a task
```

**Status codes**, one meaning each:

```
400 → Malformed request (it can't be parsed)
401 → Not authenticated
403 → Authenticated, not authorized
404 → Resource not found
409 → Conflict (duplicate, version mismatch)
422 → Validation failed (semantically invalid)
500 → Server error (never expose internal details)
```

**Pagination**: every list procedure paginates from its first version, because adding it later changes the response shape.

```typescript
// Request
GET /api/tasks?page=1&pageSize=20&sortBy=createdAt&sortOrder=desc

// Response
{
  "data": [...],
  "pagination": { "page": 1, "pageSize": 20, "totalItems": 142, "totalPages": 8 }
}
```

**Filtering**: query parameters, as in `GET /api/tasks?status=in_progress&assignee=user123&createdAfter=2025-01-01`.

**Partial updates**: `PATCH` takes a partial object and changes only what it's given. `PUT` needs the full object every time.

## TypeScript patterns

**Discriminated unions for variants**, so each variant is explicit and the caller's `switch` narrows the type:

```typescript
type TaskStatus =
  | { kind: 'pending' }
  | { kind: 'in_progress'; assignee: string; startedAt: Date }
  | { kind: 'completed'; completedAt: Date; completedBy: string }
  | { kind: 'cancelled'; reason: string; cancelledAt: Date };
```

**Separate input and output types**: the input is what the caller provides, and the output adds the server-generated fields.

```typescript
interface CreateTaskInput {
  title: string;
  description?: string;
}

interface Task {
  id: string;
  title: string;
  description: string | null;
  createdAt: Date;
  updatedAt: Date;
  createdBy: string;
}
```

**Branded types for IDs**, so a `UserId` passed where a `TaskId` belongs fails the build:

```typescript
type TaskId = string & { readonly __brand: 'TaskId' };
type UserId = string & { readonly __brand: 'UserId' };

function getTask(id: TaskId): Promise<Task> { ... }
```
