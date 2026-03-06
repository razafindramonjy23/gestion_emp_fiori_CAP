using EmployeeService as service from '../../srv/employee-service';

using from '@sap/cds/common';

// ══════════════════════════════════════════
// VALUE HELPS
// ══════════════════════════════════════════
annotate service.Employees with {

  Status @(
    Common.ValueListWithFixedValues: true,
    Common.ValueList: {
      $Type         : 'Common.ValueListType',
      CollectionPath: 'StatusVH',
      Parameters    : [
        {
          $Type            : 'Common.ValueListParameterOut',
          LocalDataProperty: Status,
          ValueListProperty: 'code'
        },
        {
          $Type            : 'Common.ValueListParameterDisplayOnly',
          ValueListProperty: 'name'
        }
      ]
    }
  );

  Department @(
    //Common.ValueListWithFixedValues: true,
    Common.ValueList: {
      $Type         : 'Common.ValueListType',
      CollectionPath: 'DepartmentVH',
      Parameters    : [
        {
          $Type            : 'Common.ValueListParameterOut',
          LocalDataProperty: Department,
          ValueListProperty: 'code'
        },
        {
          $Type            : 'Common.ValueListParameterDisplayOnly',
          ValueListProperty: 'name'
        }
      ]
    }
  );

  ManagerId @(
    Common.ValueList: {
      $Type         : 'Common.ValueListType',
      CollectionPath: 'Employees',
      Parameters    : [
        {
          $Type            : 'Common.ValueListParameterOut',
          LocalDataProperty: ManagerId,
          ValueListProperty: 'EmployeeId'
        },
        {
          $Type            : 'Common.ValueListParameterDisplayOnly',
          ValueListProperty: 'FullName'
        }
      ]
    }
  );
}

annotate service.Comments with {

  CommentType @(
    Common.ValueListWithFixedValues: true,
    Common.ValueList: {
      $Type         : 'Common.ValueListType',
      CollectionPath: 'CommentTypeVH',
      Parameters    : [
        {
          $Type            : 'Common.ValueListParameterOut',
          LocalDataProperty: CommentType,
          ValueListProperty: 'code'
        },
        {
          $Type            : 'Common.ValueListParameterDisplayOnly',
          ValueListProperty: 'name'
        }
      ]
    }
  );

  Rating @(
    Common.ValueListWithFixedValues: true,
    Common.ValueList: {
      $Type         : 'Common.ValueListType',
      CollectionPath: 'RatingVH',
      Parameters    : [
        {
          $Type            : 'Common.ValueListParameterOut',
          LocalDataProperty: Rating,
          ValueListProperty: 'code'
        },
        {
          $Type            : 'Common.ValueListParameterDisplayOnly',
          ValueListProperty: 'name'
        }
      ]
    }
  );
}

// ══════════════════════════════════════════
// EMPLOYEES UI
// ══════════════════════════════════════════
annotate service.Employees with @(

  UI.HeaderInfo: {
    TypeName       : 'Employee',
    TypeNamePlural : 'Employees',
    ImageUrl       : PhotoUrl,
    Title          : { Value: FullName },
    Description    : { Value: PositionTitle }
  },

  UI.SelectionFields: [
    FirstName, LastName, Department, Status
  ],

  UI.LineItem: [
    { $Type: 'UI.DataField', Value: EmployeeId,    Label: 'ID'         },
    { $Type: 'UI.DataField', Value: FirstName,     Label: 'First Name' },
    { $Type: 'UI.DataField', Value: LastName,      Label: 'Last Name'  },
    { $Type: 'UI.DataField', Value: Department,    Label: 'Department' },
    { $Type: 'UI.DataField', Value: PositionTitle, Label: 'Position'   },
    { $Type: 'UI.DataField', Value: Email,         Label: 'Email'      },
    {
      $Type      : 'UI.DataFieldWithCriticality',
      Value      : Status,
      Label      : 'Status',
      Criticality: StatusCriticality
    }
  ],

  UI.Facets: [
    {
      $Type : 'UI.CollectionFacet',
      ID    : 'EmployeeInfo',
      Label : 'Employee Information',
      Facets: [
        { $Type: 'UI.ReferenceFacet', ID: 'GeneralInfo', Label: 'General Info',    Target: '@UI.FieldGroup#GeneralInfo' },
        { $Type: 'UI.ReferenceFacet', ID: 'ContactInfo', Label: 'Contact Info',    Target: '@UI.FieldGroup#ContactInfo' },
        { $Type: 'UI.ReferenceFacet', ID: 'SalaryInfo',  Label: 'Salary & Status', Target: '@UI.FieldGroup#SalaryInfo'  }
      ]
    },
    {
      $Type : 'UI.ReferenceFacet',
      ID    : 'Comments',
      Label : 'Comments',
      Target: 'Comments/@UI.LineItem'
    }
  ],

  UI.FieldGroup#GeneralInfo: {
    $Type: 'UI.FieldGroupType',
    Data : [
      { $Type: 'UI.DataField', Value: EmployeeId,    Label: 'Employee ID' },
      { $Type: 'UI.DataField', Value: FirstName,     Label: 'First Name'  },
      { $Type: 'UI.DataField', Value: LastName,      Label: 'Last Name'   },
      { $Type: 'UI.DataField', Value: Department,    Label: 'Department'  },
      { $Type: 'UI.DataField', Value: PositionTitle, Label: 'Position'    },
      { $Type: 'UI.DataField', Value: HireDate,      Label: 'Hire Date'   },
      { $Type: 'UI.DataField', Value: ManagerId,     Label: 'Manager'     },
      { $Type: 'UI.DataField', Value: PhotoUrl,      Label: 'Photo URL'   }
    ]
  },

  UI.FieldGroup#ContactInfo: {
    $Type: 'UI.FieldGroupType',
    Data : [
      { $Type: 'UI.DataField', Value: Email, Label: 'Email' },
      { $Type: 'UI.DataField', Value: Phone, Label: 'Phone' }
    ]
  },

  UI.FieldGroup#SalaryInfo: {
    $Type: 'UI.FieldGroupType',
    Data : [
      { $Type: 'UI.DataField', Value: Salary, Label: 'Salary' },
      {
        $Type      : 'UI.DataFieldWithCriticality',
        Value      : Status,
        Label      : 'Status',
        Criticality: StatusCriticality
      },
      { $Type: 'UI.DataField', Value: CreatedBy, Label: 'Created By' },
      { $Type: 'UI.DataField', Value: ChangedBy, Label: 'Changed By' }
    ]
  }
);

// ══════════════════════════════════════════
// COMMENTS UI
// ══════════════════════════════════════════
annotate service.Comments with @(

  UI.HeaderInfo: {
    TypeName       : 'Comment',
    TypeNamePlural : 'Comments',
    Title          : { Value: CommentType }
  },

  UI.LineItem: [
    { $Type: 'UI.DataField', Value: CommentText, Label: 'Comment'    },
    { $Type: 'UI.DataField', Value: CommentType, Label: 'Type'       },
    { $Type: 'UI.DataField', Value: Rating,      Label: 'Rating'     },
    { $Type: 'UI.DataField', Value: CreatedBy,   Label: 'Created By' },
    { $Type: 'UI.DataField', Value: CreatedDate, Label: 'Date'       }
  ],

  UI.Facets: [{
    $Type : 'UI.ReferenceFacet',
    Label : 'Comment Detail',
    Target: '@UI.FieldGroup#CommentDetail'
  }],

  UI.FieldGroup#CommentDetail: {
    $Type: 'UI.FieldGroupType',
    Data : [
      { $Type: 'UI.DataField', Value: CommentText, Label: 'Comment'    },
      { $Type: 'UI.DataField', Value: CommentType, Label: 'Type'       },
      { $Type: 'UI.DataField', Value: Rating,      Label: 'Rating'     },
      { $Type: 'UI.DataField', Value: CreatedBy,   Label: 'Created By' },
      { $Type: 'UI.DataField', Value: CreatedDate, Label: 'Date'       }
    ]
  }
);
