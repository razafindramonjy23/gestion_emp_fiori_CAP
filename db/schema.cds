namespace ztra.employee;

using { cuid, managed, sap.common.CodeList } from '@sap/cds/common';

// ══════════════════════════════════════════
// TABLE EMPLOYEES
// ══════════════════════════════════════════
entity Employees {
  key EmployeeId    : Integer;
      FirstName     : String(50)  not null;
      LastName      : String(50)  not null;
      FullName      : String(101) = FirstName || ' ' || LastName;
      Email         : String(100) not null;
      Phone         : String(20);
      Department    : String(50);
      PositionTitle : String(50);
      HireDate      : Date;
      Salary        : Decimal(13,2);
      Status        : String(1)   default 'A';
      ManagerId     : Integer;

      PhotoUrl      : String(255);
      PhotoData     : LargeBinary;
      PhotoMimeType : String(10);

      CreatedBy     : String(12);
      ChangedBy     : String(12);

      Comments      : Composition of many Comments
                        on Comments.EmployeeId = $self.EmployeeId;

      Leaves        : Composition of many Leaves
                        on Leaves.EmployeeId = $self.EmployeeId;

      Manager       : Association to Employees
                        on Manager.EmployeeId = ManagerId;

      StatusCriticality : Integer = case Status
                            when 'A' then 3
                            when 'I' then 1
                            else 2
                          end;
}

// ══════════════════════════════════════════
// TABLE COMMENTS
// ══════════════════════════════════════════
entity Comments {
  key CommentId   : Integer;
      EmployeeId  : Integer    not null;
      CommentText : String(500) not null;
      CommentType : String(1)  default 'G';
      Rating      : Integer    default 1;
      CreatedBy   : String(12);
      CreatedDate : Date;

      Employee    : Association to Employees
                      on Employee.EmployeeId = EmployeeId;
}

// ══════════════════════════════════════════
// TABLE LEAVES (CONGÉS)
// ══════════════════════════════════════════
entity Leaves {
  key LeaveId     : Integer;
      EmployeeId  : Integer    not null;
      LeaveType   : String(2)  default 'CA';
      StartDate   : Date       not null;
      EndDate     : Date       not null;
      Days        : Integer;
      Reason      : String(500);
      Status      : String(2)  default 'PE';
      ApprovedBy  : String(12);
      ApprovedAt  : Date;
      CreatedBy   : String(12);
      CreatedAt   : Date;

      StatusCriticality : Integer = case Status
                            when 'AP' then 3
                            when 'RE' then 1
                            else 2
                          end;

      Employee    : Association to Employees
                      on Employee.EmployeeId = EmployeeId;
}

// ══════════════════════════════════════════
// VALUE HELPS
// ══════════════════════════════════════════
entity StatusVH {
  key code : String(1);
      name : String(20);
}

entity DepartmentVH {
  key code : String(50);
      name : String(50);
}

entity CommentTypeVH {
  key code : String(1);
      name : String(20);
}

entity RatingVH {
  key code : Integer;
      name : String(20);
}

entity LeaveTypeVH {
  key code : String(2);
      name : String(30);
}

entity LeaveStatusVH {
  key code : String(2);
      name : String(30);
}