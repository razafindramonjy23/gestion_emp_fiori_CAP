using { ztra.employee as db } from '../db/schema';

service EmployeeService {

  @odata.draft.enabled
  @cds.redirection.target: true
  entity Employees as projection on db.Employees;

  entity Comments as projection on db.Comments;

  // ── Value Helps ──────────────────────────
  @readonly entity StatusVH      as select from db.StatusVH;
  @readonly entity DepartmentVH  as select from db.DepartmentVH;
  @readonly entity CommentTypeVH as select from db.CommentTypeVH;
  @readonly entity RatingVH      as select from db.RatingVH;

  // ── Upload Photo ─────────────────────────
  action uploadPhoto(
    employeeId : String(10),
    photoBase64: String,
    mimeType   : String(100)
  ) returns String;
}