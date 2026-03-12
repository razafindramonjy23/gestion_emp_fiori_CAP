using { ztra.employee as db } from '../db/schema';
service EmployeeService {
  // ── Employees (draft enabled) ─────────────
  @odata.draft.enabled
  @cds.redirection.target: true
  entity Employees as projection on db.Employees
    actions {
      action activate()   returns Employees;
      action deactivate() returns Employees;
    };
  // ── Comments (PAS de draft, composition via Employees) ──
  entity Comments as projection on db.Comments {
    ID,
    CommentId,
    EmployeeID,
    CommentText,
    CommentType,
    Rating,
    CreatedBy,
    CreatedDate,
    Employee
  };
  // ── Leaves ────────────────────────────────
  entity Leaves as projection on db.Leaves
    actions {
      action approve() returns Leaves;
      action reject()  returns Leaves;
    };
  // ── Value Helps ───────────────────────────
  @readonly entity StatusVH      as select from db.StatusVH;
  @readonly entity DepartmentVH  as select from db.DepartmentVH;
  @readonly entity CommentTypeVH as select from db.CommentTypeVH;
  @readonly entity RatingVH      as select from db.RatingVH;
  @readonly entity LeaveTypeVH   as select from db.LeaveTypeVH;
  @readonly entity LeaveStatusVH as select from db.LeaveStatusVH;
  // ── Upload Photo ──────────────────────────
  action uploadPhoto(
    employeeId  : UUID,
    photoBase64 : String,
    mimeType    : String(100)
  ) returns String;
}