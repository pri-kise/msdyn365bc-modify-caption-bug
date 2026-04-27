pageextension 50200 "PTE_B Item Card Ext. App2" extends "Item Card"
{
    layout
    {
        addafter(Description)
        {
            field("PTE_B Description 3"; Rec."PTE_B Description 3")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the third description (defined in App2).';
            }
        }
        modify("PTE_A External Item No. 2")
        {
            Caption = 'Wholesale No.';
        }
    }
}
