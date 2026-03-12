const cds = require('@sap/cds');

module.exports = cds.service.impl(async function () {

  const { Employees, Comments, Leaves } = this.entities;

  // ════════════════════════════════════════
  // EMPLOYEES
  // ════════════════════════════════════════

  this.before('CREATE', Employees, async (req) => {
    const data = req.data;

    // Auto-incrément EmployeeId à la sauvegarde finale
    const db     = await cds.connect.to('db');
    const result = await db.run(
      SELECT.one.from('ztra_employee_Employees').columns('max(EmployeeId) as maxId')
    );
    data.EmployeeId = (result?.maxId || 0) + 1;

    // Validations
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    if (!data.Email || !emailRegex.test(data.Email))
      return req.error(400, 'Email invalide');
    if (data.HireDate && data.HireDate > new Date().toISOString().split('T')[0])
      return req.error(400, 'Date embauche ne peut pas être dans le futur');
    if (data.Salary && data.Salary < 0)
      return req.error(400, 'Salaire ne peut pas être négatif');

    if (!data.Status) data.Status = 'A';
    data.CreatedBy = req.user?.id || 'SYSTEM';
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
    const { ID } = req.params[0];
    await DELETE.from(Comments).where({ EmployeeID: ID });
    await DELETE.from(Leaves).where({ EmployeeID: ID });
  });

  this.on('activate', async (req) => {
    const { ID } = req.params[0];
    await UPDATE(Employees)
      .set({ Status: 'A', ChangedBy: req.user?.id || 'SYSTEM' })
      .where({ ID });
    return await SELECT.one.from(Employees).where({ ID });
  });

  this.on('deactivate', async (req) => {
    const { ID } = req.params[0];
    await UPDATE(Employees)
      .set({ Status: 'I', ChangedBy: req.user?.id || 'SYSTEM' })
      .where({ ID });
    return await SELECT.one.from(Employees).where({ ID });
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
      .where({ ID: employeeId });
    return `Photo uploadée`;
  });

  // ════════════════════════════════════════
  // COMMENTS
  // ════════════════════════════════════════

  this.before('NEW', 'Comments', async (req) => {
    const data = req.data;
    const db     = await cds.connect.to('db');
    const result = await db.run(
      SELECT.one.from('ztra_employee_Comments').columns('max(CommentId) as maxId')
    );
    data.CommentId   = (result?.maxId || 0) + 1;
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
    const db     = await cds.connect.to('db');
    const result = await db.run(
      SELECT.one.from('ztra_employee_Leaves').columns('max(LeaveId) as maxId')
    );
    data.LeaveId   = (result?.maxId || 0) + 1;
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
    const { ID } = req.params[0];
    await UPDATE(Leaves)
      .set({
        Status    : 'AP',
        ApprovedBy: req.user?.id || 'SYSTEM',
        ApprovedAt: new Date().toISOString().split('T')[0]
      })
      .where({ ID });
    return await SELECT.one.from(Leaves).where({ ID });
  });

  this.on('reject', async (req) => {
    const { ID } = req.params[0];
    await UPDATE(Leaves)
      .set({
        Status    : 'RE',
        ApprovedBy: req.user?.id || 'SYSTEM',
        ApprovedAt: new Date().toISOString().split('T')[0]
      })
      .where({ ID });
    return await SELECT.one.from(Leaves).where({ ID });
  });

});
