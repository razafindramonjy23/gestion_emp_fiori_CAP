namespace ztra.employee;

using { cuid, managed, sap.common.CodeList } from '@sap/cds/common';

// ══════════════════════════════════════════
// TABLE EMPLOYEES
// ══════════════════════════════════════════
entity Employees {
  key EmployeeId    : String(10);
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
      ManagerId     : String(10);

      // Photos en base64
      PhotoUrl      : String(255);
      PhotoData     : LargeBinary;
      PhotoMimeType : String(10);

      CreatedBy     : String(12);
      ChangedBy     : String(12);

      // Association vers commentaires
      Comments      : Composition of many Comments
                        on Comments.EmployeeId = $self.EmployeeId;

      // Association vers manager
      Manager       : Association to Employees
                        on Manager.EmployeeId = ManagerId;

      // Champ virtuel pour criticité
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
  key CommentId   : String(32);
      EmployeeId  : String(10) not null;
      CommentText : String(500) not null;
      CommentType : String(1)  default 'G';
      Rating      : Integer    default 1;
      CreatedBy   : String(12);
      CreatedDate : Date;

      // Association retour vers employé
      Employee    : Association to Employees
                      on Employee.EmployeeId = EmployeeId;
}

// ══════════════════════════════════════════
// VALUE HELP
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