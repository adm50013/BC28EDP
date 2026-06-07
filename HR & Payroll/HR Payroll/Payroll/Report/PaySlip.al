report 33066361 PaySlip
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultRenderingLayout = LayoutName;

    dataset
    {
        dataitem("Payroll Line Detail"; "Payroll Line Detail")
        {
            column(Salary_Cycle_Code; "Salary Cycle Code")
            {

            }
            column(Employee_No_; "Employee No.")
            {

            }
            column(Component_Code; "Component Code")
            {

            }
            column(Type; Type) { }
            column(Statutory_Type; "Statutory Type") { }
            column(Amount; Amount) { }
        }
    }

    requestpage
    {
        AboutTitle = 'Teaching tip title';
        AboutText = 'Teaching tip content';
        layout
        {
            area(Content)
            {
                group(GroupName)
                {
                    field(Name; "Payroll Line Detail"."Salary Cycle Code")
                    {

                    }
                }
            }
        }

        actions
        {
            area(processing)
            {
                action(LayoutName)
                {

                }
            }
        }
    }

    rendering
    {
        layout(LayoutName)
        {
            Type = RDLC;

            LayoutFile = 'HR Payroll\Payroll\Report\PaySlip.rdlc';
        }
    }

    var
        myInt: Integer;
}