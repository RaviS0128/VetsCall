using System;
using System.Data;
using System.Data.SqlClient;
using VetsCall.DAL;
using VetsCall.Web.Controls;

namespace VetsCall.Web.Pages.Clinical
{
    public partial class VaccineCertificates : BaseSecurePage
    {
        protected override string RequiredPermissionKey => "CLINICAL.CERTIFICATES.VIEW";
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                gvCerts.DataSource = SqlHelper.ExecuteDataTable("SELECT CertificateID, CertType, CertificateNo, IssuedDate, ExpiryDate FROM dbo.IssuedCertificates WHERE ClinicID=@C ORDER BY IssuedDate DESC", CommandType.Text, new SqlParameter("@C", CurrentClinicId));
                gvCerts.DataBind();
            }
        }
    }
}