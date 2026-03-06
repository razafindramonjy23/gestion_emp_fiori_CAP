sap.ui.define([
    "sap/fe/test/JourneyRunner",
	"zmanageemployeetra/test/integration/pages/EmployeesList",
	"zmanageemployeetra/test/integration/pages/EmployeesObjectPage",
	"zmanageemployeetra/test/integration/pages/CommentsObjectPage"
], function (JourneyRunner, EmployeesList, EmployeesObjectPage, CommentsObjectPage) {
    'use strict';

    var runner = new JourneyRunner({
        launchUrl: sap.ui.require.toUrl('zmanageemployeetra') + '/test/flp.html#app-preview',
        pages: {
			onTheEmployeesList: EmployeesList,
			onTheEmployeesObjectPage: EmployeesObjectPage,
			onTheCommentsObjectPage: CommentsObjectPage
        },
        async: true
    });

    return runner;
});

