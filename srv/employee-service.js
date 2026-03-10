const cds = require('@sap/cds');

module.exports = cds.service.impl(async function () {

  const { Employees, Comments, Leaves } = this.entities;

  // ════════════════════════════════════════
  // EMPLOYEES
  // ════════════════════════════════════════

  this.before('NEW', 'Employees', async (req) => {
    const data = req.data;

    const { Employees } = cds.entities('ztra.employee');
    
    // Max dans table active
    const result = await cds.run(
      SELECT.one.from(Employees).columns('max(EmployeeId) as maxId')
    );
    const currentMax = result?.maxId || 0;

    // Max dans drafts
    let draftMax = 0;
    try {
      const allDrafts = await cds.run(
        SELECT.from('EmployeeService.Employees.drafts')
          .columns('EmployeeId')
          .where('EmployeeId IS NOT NULL')
      );
      draftMax = allDrafts.reduce((max, d) => {
        const num = Number(d.EmployeeId) || 0;
        return num > max ? num : max;
      }, 0);
    } catch (e) { draftMax = 0; }

    data.EmployeeId = Math.max(currentMax, draftMax) + 1;
    if (!data.Status) data.Status = 'A';
    data.CreatedBy = req.user?.id || 'SYSTEM';
    data.ChangedBy = req.user?.id || 'SYSTEM';
});

  this.before('CREATE', Employees, async (req) => {
    const data = req.data;
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    if (!data.Email || !emailRegex.test(data.Email))
      return req.error(400, 'Email invalide');
    if (data.HireDate && data.HireDate > new Date().toISOString().split('T')[0])
      return req.error(400, 'Date embauche ne peut pas être dans le futur');
    if (data.Salary && data.Salary < 0)
      return req.error(400, 'Salaire ne peut pas être négatif');
    data.ChangedBy = req.user?.id || 'SYSTEM';
  });

  this.before('UPDATE', Employees, async (req) => {
    const data = req.data;
    if (data.Email) {
      const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
      if (!emailRegex.test(data.Email))
        return req.error(400, 'Email invalide');
    }
    if (data.Salary && data.Salary < 0)
      return req.error(400, 'Salaire ne peut pas être négatif');
    data.ChangedBy = req.user?.id || 'SYSTEM';
  });

  this.before('DELETE', Employees, async (req) => {
    const { EmployeeId } = req.params[0];
    await DELETE.from(Comments).where({ EmployeeId });
    await DELETE.from(Leaves).where({ EmployeeId });
  });

  this.on('activate', async (req) => {
    const { EmployeeId } = req.params[0];
    await UPDATE(Employees)
      .set({ Status: 'A', ChangedBy: req.user?.id || 'SYSTEM' })
      .where({ EmployeeId });
    return await SELECT.one.from(Employees).where({ EmployeeId });
  });

  this.on('deactivate', async (req) => {
    const { EmployeeId } = req.params[0];
    await UPDATE(Employees)
      .set({ Status: 'I', ChangedBy: req.user?.id || 'SYSTEM' })
      .where({ EmployeeId });
    return await SELECT.one.from(Employees).where({ EmployeeId });
  });

  this.on('uploadPhoto', async (req) => {
    const { employeeId, photoBase64, mimeType } = req.data;
    if (!employeeId || !photoBase64)
      return req.error(400, 'Employee ID et photo requis');
    await UPDATE(Employees)
      .set({
        PhotoData    : Buffer.from(photoBase64, 'base64'),
        PhotoMimeType: mimeType || 'image/jpeg',
        PhotoUrl     : `data:${mimeType};base64,${photoBase64}`
      })
      .where({ EmployeeId: employeeId });
    return `Photo uploadée pour l'employé ${employeeId}`;
  });

  // ════════════════════════════════════════
  // COMMENTS
  // ════════════════════════════════════════

  this.before('NEW', 'Comments', async (req) => {
    const data = req.data;
    const { Comments } = cds.entities('ztra.employee');
    const result = await cds.run(
      SELECT.one.from(Comments).columns('max(CommentId) as maxId')
    );
    const currentMax = result?.maxId || 0;

    let draftMax = 0;
    try {
      const allDrafts = await SELECT
        .from('EmployeeService.Comments.drafts')
        .columns('CommentId')
        .where('CommentId IS NOT NULL');
      draftMax = allDrafts.reduce((max, d) => {
        const num = d.CommentId || 0;
        return num > max ? num : max;
      }, 0);
    } catch (e) { draftMax = 0; }

    data.CommentId   = Math.max(currentMax, draftMax) + 1;
    data.CreatedBy   = req.user?.id || 'SYSTEM';
    data.CreatedDate = new Date().toISOString().split('T')[0];
    if (!data.CommentType) data.CommentType = 'G';
    if (!data.Rating)      data.Rating = 1;
  });

  this.before('CREATE', Comments, async (req) => {
    const data = req.data;
    if (!data.CommentText)
      return req.error(400, 'Comment text is required');
  });

  // ════════════════════════════════════════
  // LEAVES (CONGÉS)
  // ════════════════════════════════════════

  this.before('NEW', 'Leaves', async (req) => {
    const data = req.data;
    const { Leaves } = cds.entities('ztra.employee');
    const result = await cds.run(
      SELECT.one.from(Leaves).columns('max(LeaveId) as maxId')
    );
    const currentMax = result?.maxId || 0;

    let draftMax = 0;
    try {
      const allDrafts = await SELECT
        .from('EmployeeService.Leaves.drafts')
        .columns('LeaveId')
        .where('LeaveId IS NOT NULL');
      draftMax = allDrafts.reduce((max, d) => {
        const num = d.LeaveId || 0;
        return num > max ? num : max;
      }, 0);
    } catch (e) { draftMax = 0; }

    data.LeaveId   = Math.max(currentMax, draftMax) + 1;
    data.Status    = 'PE';
    data.CreatedBy = req.user?.id || 'SYSTEM';
    data.CreatedAt = new Date().toISOString().split('T')[0];
    if (!data.LeaveType) data.LeaveType = 'CA';
  });

  this.before('CREATE', Leaves, async (req) => {
    const data = req.data;

    if (!data.StartDate || !data.EndDate)
      return req.error(400, 'Dates de début et fin requises');
    if (data.StartDate > data.EndDate)
      return req.error(400, 'La date de début doit être avant la date de fin');

    const start   = new Date(data.StartDate);
    const end     = new Date(data.EndDate);
    let days      = 0;
    const current = new Date(start);
    while (current <= end) {
      const day = current.getDay();
      if (day !== 0 && day !== 6) days++;
      current.setDate(current.getDate() + 1);
    }
    data.Days = days;

    if (data.Days === 0)
      return req.error(400, 'La période ne contient aucun jour ouvrable');
  });

  this.on('approve', async (req) => {
    const { LeaveId } = req.params[0];
    await UPDATE(Leaves)
      .set({
        Status    : 'AP',
        ApprovedBy: req.user?.id || 'SYSTEM',
        ApprovedAt: new Date().toISOString().split('T')[0]
      })
      .where({ LeaveId });
    return await SELECT.one.from(Leaves).where({ LeaveId });
  });

  this.on('reject', async (req) => {
    const { LeaveId } = req.params[0];
    await UPDATE(Leaves)
      .set({
        Status    : 'RE',
        ApprovedBy: req.user?.id || 'SYSTEM',
        ApprovedAt: new Date().toISOString().split('T')[0]
      })
      .where({ LeaveId });
    return await SELECT.one.from(Leaves).where({ LeaveId });
  });

});
