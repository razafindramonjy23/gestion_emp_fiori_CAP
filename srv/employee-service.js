const cds = require('@sap/cds');

module.exports = cds.service.impl(async function () {

  const { Employees, Comments } = this.entities;

  // ── BEFORE CREATE Employee ──────────────
  this.before('CREATE', Employees, async (req) => {
    const data = req.data;

    // Validations
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    if (!data.Email || !emailRegex.test(data.Email))
      return req.error(400, 'Email invalide');

    if (data.HireDate && data.HireDate > new Date().toISOString().split('T')[0])
      return req.error(400, 'Date embauche ne peut pas être dans le futur');

    if (data.Salary && data.Salary < 0)
      return req.error(400, 'Salaire ne peut pas être négatif');

    // Générer EmployeeId auto
    const result  = await SELECT.one`max(EmployeeId) as maxId`.from(Employees);
    const maxId   = parseInt(result?.maxId || '0');
    data.EmployeeId = String(maxId + 1);

    // Valeurs par défaut
    if (!data.Status) data.Status = 'A';
    data.CreatedBy = req.user?.id || 'SYSTEM';
    data.ChangedBy = req.user?.id || 'SYSTEM';
  });

  // ── BEFORE UPDATE Employee ──────────────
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

  // ── BEFORE DELETE Employee ──────────────
  this.before('DELETE', Employees, async (req) => {
    const { EmployeeId } = req.params[0];
    await DELETE.from(Comments).where({ EmployeeId });
  });

  // ── BEFORE CREATE Comment ───────────────
  this.before('CREATE', Comments, async (req) => {
    const data = req.data;

    if (!data.CommentText)
      return req.error(400, 'Comment text is required');

    data.CommentId   = new Date().getTime().toString();
    data.CreatedBy   = req.user?.id || 'SYSTEM';
    data.CreatedDate = new Date().toISOString().split('T')[0];

    if (!data.CommentType)                   data.CommentType = 'G';
    if (data.Rating < 1 || data.Rating > 5)  data.Rating = 1;
  });

  // ── ACTION Upload Photo ─────────────────
  this.on('uploadPhoto', async (req) => {
    const { employeeId, photoBase64, mimeType } = req.data;

    if (!employeeId || !photoBase64)
      return req.error(400, 'Employee ID et photo requis');

    const photoBuffer = Buffer.from(photoBase64, 'base64');

    await UPDATE(Employees)
      .set({
        PhotoData    : photoBuffer,
        PhotoMimeType: mimeType || 'image/jpeg',
        PhotoUrl     : `data:${mimeType};base64,${photoBase64}`
      })
      .where({ EmployeeId: employeeId });

    return `Photo uploadée pour l'employé ${employeeId}`;
  });

});