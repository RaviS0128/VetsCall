using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Dashboard
{
    public partial class ExecutiveDashboard : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "DASHBOARD.KPI.VIEW";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                DataTable kpi = SqlHelper.ExecuteDataTable("dbo.usp_GetClinicPerformanceDashboard", CommandType.StoredProcedure,
                    new SqlParameter("@ClinicID", CurrentClinicId),
                    new SqlParameter("@FromDate", DateTime.Today.AddDays(-30)),
                    new SqlParameter("@ToDate", DateTime.Today));

                if (kpi.Rows.Count > 0)
                {
                    var r = kpi.Rows[0];
                    litClients.Text = r["NewClients"].ToString();
                    litPatients.Text = r["NewPatients"].ToString();
                    litAppts.Text = r["TotalAppointments"].ToString();
                    litVaccines.Text = r["VaccinesDueNext30Days"].ToString();
                    litIpd.Text = r["ActiveInPatients"].ToString();
                }

                gvExpiry.DataSource = SqlHelper.ExecuteDataTable(@"
                    SELECT g.ItemName, b.QtyOnHand, b.BatchNumber, b.ExpiryDate
                    FROM dbo.StockBatches b INNER JOIN dbo.GoodsServices g ON g.ItemID = b.ItemID
                    WHERE b.ClinicID = @C AND b.QtyOnHand > 0 AND b.ExpiryDate <= DATEADD(DAY, 30, GETDATE())
                    ORDER BY b.ExpiryDate ASC;", CommandType.Text, new SqlParameter("@C", CurrentClinicId));
                gvExpiry.DataBind();
            }
        }
    }
}