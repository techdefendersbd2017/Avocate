using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Avocate.CaseManagement.CasesInformation
{
    public partial class CaseEntry : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {

        }

        protected void btnSave_Click(object sender, EventArgs e)
        {

        }

        protected void btnAddParty_Click(object sender, EventArgs e)
        {

        }

        protected void rptParties_ItemCommand(object source, RepeaterCommandEventArgs e)
        {

        }

        protected void BtnAddNew_Click(object sender, EventArgs e)
        {
            pnlDetails.Visible = true;
            pnlList.Visible = false;
        }

        protected void btnShow_Click(object sender, EventArgs e)
        {

        }

        protected void gvCaseList_RowCommand(object sender, GridViewCommandEventArgs e)
        {

        }

        protected void Button2_Click(object sender, EventArgs e)
        {
            pnlDetails.Visible = false;
            pnlList.Visible = true;
        }

        protected void gvParties_RowCommand(object sender, GridViewCommandEventArgs e)
        {

        }

        protected void btnCancel_Click(object sender, EventArgs e)
        {

        }

        protected void btnClientBackToList_Click(object sender, EventArgs e)
        {

        }

        protected void btnClientNext_Click(object sender, EventArgs e)
        {

        }

        protected void lnkChangeClient_Click(object sender, EventArgs e)
        {

        }
    }
}