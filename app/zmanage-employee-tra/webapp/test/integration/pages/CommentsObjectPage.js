sap.ui.define(['sap/fe/test/ObjectPage'], function(ObjectPage) {
    'use strict';

    var CustomPageDefinitions = {
        actions: {},
        assertions: {}
    };

    return new ObjectPage(
        {
            appId: 'zmanageemployeetra',
            componentId: 'CommentsObjectPage',
            contextPath: '/Employees/Comments'
        },
        CustomPageDefinitions
    );
});