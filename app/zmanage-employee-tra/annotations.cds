using EmployeeService as service from '../../srv/employee-service';

// ══════════════════════════════════════════
// CACHER IDs
// ══════════════════════════════════════════
annotate service.Employees with {
  EmployeeId @( UI.Hidden: true, Common.FieldControl: #ReadOnly );
}
annotate service.Comments with {
  CommentId  @( UI.Hidden: true );
  EmployeeId @( UI.Hidden: true );
}
annotate service.Leaves with {
  LeaveId    @( UI.Hidden: true );
  EmployeeId @( UI.Hidden: true );
  ApprovedBy @( UI.Hidden: true );
  ApprovedAt @( UI.Hidden: true );
}

// ══════════════════════════════════════════
// VALUE HELPS EMPLOYEES
// ══════════════════════════════════════════
annotate service.Employees with {
  Status @(
    Common.FieldControl             : #Optional,
    Common.ValueListWithFixedValues : true,
    Common.ValueList: {
      CollectionPath: 'StatusVH',
      Parameters: [
        { $Type: 'Common.ValueListParameterOut',         LocalDataProperty: Status,     ValueListProperty: 'code' },
        { $Type: 'Common.ValueListParameterDisplayOnly', ValueListProperty: 'name' }
      ]
    }
  );
  Department @(
    Common.ValueList: {
      CollectionPath: 'DepartmentVH',
      Parameters: [
        { $Type: 'Common.ValueListParameterOut',         LocalDataProperty: Department, ValueListProperty: 'code' },
        { $Type: 'Common.ValueListParameterDisplayOnly', ValueListProperty: 'name' }
      ]
    }
  );
  ManagerId @(
    Common.ValueList: {
      CollectionPath: 'Employees',
      Parameters: [
        { $Type: 'Common.ValueListParameterOut',         LocalDataProperty: ManagerId,  ValueListProperty: 'EmployeeId' },
        { $Type: 'Common.ValueListParameterDisplayOnly', ValueListProperty: 'FullName'  }
      ]
    }
  );
}

// ══════════════════════════════════════════
// VALUE HELPS COMMENTS
// ══════════════════════════════════════════
annotate service.Comments with {
  CommentType @(
    Common.ValueListWithFixedValues: true,
    Common.ValueList: {
      CollectionPath: 'CommentTypeVH',
      Parameters: [
        { $Type: 'Common.ValueListParameterOut',         LocalDataProperty: CommentType, ValueListProperty: 'code' },
        { $Type: 'Common.ValueListParameterDisplayOnly', ValueListProperty: 'name' }
      ]
    }
  );
  Rating @(
    Common.ValueListWithFixedValues: true,
    Common.ValueList: {
      CollectionPath: 'RatingVH',
      Parameters: [
        { $Type: 'Common.ValueListParameterOut',         LocalDataProperty: Rating,      ValueListProperty: 'code' },
        { $Type: 'Common.ValueListParameterDisplayOnly', ValueListProperty: 'name' }
      ]
    }
  );
}

// ══════════════════════════════════════════
// VALUE HELPS LEAVES
// ══════════════════════════════════════════
annotate service.Leaves with {
  LeaveType @(
    Common.ValueListWithFixedValues: true,
    Common.ValueList: {
      CollectionPath: 'LeaveTypeVH',
      Parameters: [
        { $Type: 'Common.ValueListParameterOut',         LocalDataProperty: LeaveType, ValueListProperty: 'code' },
        { $Type: 'Common.ValueListParameterDisplayOnly', ValueListProperty: 'name' }
      ]
    }
  );
  Status @(
    Common.FieldControl             : #Optional,
    Common.ValueListWithFixedValues : true,
    Common.ValueList: {
      CollectionPath: 'LeaveStatusVH',
      Parameters: [
        { $Type: 'Common.ValueListParameterOut',         LocalDataProperty: Status, ValueListProperty: 'code' },
        { $Type: 'Common.ValueListParameterDisplayOnly', ValueListProperty: 'name' }
      ]
    }
  );
  EmployeeId @(
    Common.ValueList: {
      CollectionPath: 'Employees',
      Parameters: [
        { $Type: 'Common.ValueListParameterOut',         LocalDataProperty: EmployeeId, ValueListProperty: 'EmployeeId' },
        { $Type: 'Common.ValueListParameterDisplayOnly', ValueListProperty: 'FullName'  }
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

  UI.Identification: [
    { $Type: 'UI.DataFieldForAction', Label: '✅ Activer',    Action: 'EmployeeService.Employees_activate'   },
    { $Type: 'UI.DataFieldForAction', Label: '🚫 Désactiver', Action: 'EmployeeService.Employees_deactivate' }
  ],

  UI.SelectionFields: [ FirstName, LastName, Department, Status ],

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
    { $Type: 'UI.ReferenceFacet', ID: 'Comments', Label: 'Comments', Target: 'Comments/@UI.LineItem' },
    { $Type: 'UI.ReferenceFacet', ID: 'Leaves',   Label: 'Congés',   Target: 'Leaves/@UI.LineItem'   }
  ],

  UI.FieldGroup#GeneralInfo: {
    $Type: 'UI.FieldGroupType',
    Data : [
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

// ══════════════════════════════════════════
// LEAVES UI
// ══════════════════════════════════════════
annotate service.Leaves with @(

  UI.HeaderInfo: {
    TypeName       : 'Congé',
    TypeNamePlural : 'Congés',
    Title          : { Value: LeaveType },
    Description    : { Value: Status }
  },

  UI.Identification: [
    { $Type: 'UI.DataFieldForAction', Label: '✅ Approuver', Action: 'EmployeeService.Leaves_approve' },
    { $Type: 'UI.DataFieldForAction', Label: '❌ Refuser',   Action: 'EmployeeService.Leaves_reject'  }
  ],

  UI.SelectionFields: [ LeaveType, Status ],

  UI.LineItem: [
    { $Type: 'UI.DataField', Value: LeaveType,  Label: 'Type'    },
    { $Type: 'UI.DataField', Value: StartDate,  Label: 'Début'   },
    { $Type: 'UI.DataField', Value: EndDate,    Label: 'Fin'     },
    { $Type: 'UI.DataField', Value: Days,       Label: 'Jours'   },
    {
      $Type      : 'UI.DataFieldWithCriticality',
      Value      : Status,
      Label      : 'Statut',
      Criticality: StatusCriticality
    }
  ],

  UI.Facets: [{
    $Type : 'UI.ReferenceFacet',
    Label : 'Détail Congé',
    Target: '@UI.FieldGroup#LeaveDetail'
  }],

  UI.FieldGroup#LeaveDetail: {
    $Type: 'UI.FieldGroupType',
    Data : [
      { $Type: 'UI.DataField', Value: LeaveType,  Label: 'Type de congé' },
      { $Type: 'UI.DataField', Value: StartDate,  Label: 'Date début'    },
      { $Type: 'UI.DataField', Value: EndDate,    Label: 'Date fin'      },
      { $Type: 'UI.DataField', Value: Days,       Label: 'Jours ouvrés'  },
      { $Type: 'UI.DataField', Value: Reason,     Label: 'Motif'         },
      {
        $Type      : 'UI.DataFieldWithCriticality',
        Value      : Status,
        Label      : 'Statut',
        Criticality: StatusCriticality
      },
      { $Type: 'UI.DataField', Value: CreatedBy,  Label: 'Créé par'      },
      { $Type: 'UI.DataField', Value: CreatedAt,  Label: 'Créé le'       }
    ]
  }
);