pageextension 50100 "PTE_A Item Card Ext. App1" extends "Item Card"
{
    layout
    {
        addafter(Description)
        {
            field("PTE_A External Item No."; Rec."PTE_A External Item No.")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the external item number.';
            }
        }
    }
}
