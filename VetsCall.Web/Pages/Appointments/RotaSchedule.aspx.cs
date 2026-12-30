using System;
using VetsCall.BAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Appointments
{
    public partial class RotaSchedule : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "APPOINTMENTS.ROTA.VIEW";
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack) { gvRota.DataSource = new RotaService().GetRotaByDate(CurrentClinicId, DateTime.Today); gvRota.DataBind(); }
        }
    }
}