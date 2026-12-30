using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Finance
{
    public partial class CreditDebitNotes : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "FINANCE.NOTES.VIEW";
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                gvNotes.DataSource = SqlHelper.ExecuteDataTable(@"SELECT 'CREDIT' AS Kind, CreditNoteNo AS DocNo, Amount, Reason, CreatedAt FROM dbo.CreditNotes WHERE ClinicID=@C
                    UNION ALL SELECT 'DEBIT', DebitNoteNo, Amount, Reason, CreatedAt FROM dbo.DebitNotes WHERE ClinicID=@C ORDER BY CreatedAt DESC", CommandType.Text, new SqlParameter("@C", CurrentClinicId));
                gvNotes.DataBind();
            }
        }
    }
}