using System.Windows;

namespace MyApp;

public partial class MainWindow : Window
{
    private int _count;

    public MainWindow()
    {
        InitializeComponent();
    }

    private void OnIncrement(object sender, RoutedEventArgs e)
    {
        _count++;
        CountText.Text = $"Count: {_count}";
    }
}
