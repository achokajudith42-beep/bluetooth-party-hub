import 'package:material_ui/material_ui.dart';
import 'analytics_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const  Row( 
          children:[ 
            Icon(Icons.graphic_eq, color: Colors.white, size: 22),
            SizedBox(width: 10),
            Text( 
              'SYSTEM DASHBOARD',
              style: TextStyle(  
                letterSpacing: 1.8,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          Center( 
            child: Padding( 
              padding: const EdgeInsets.only(right: 20),
              child: Text(  
                'TELEMENTRY OVERVIEW',
                style: TextStyle(  
                  fontSize: 12,
                  letterSpacing: 1,
                  color: Colors.grey[400],
                ),
              ),
            ),
          ),
        ],
      ),

body: Padding( 
  padding: const EdgeInsets.all(20),
  child: Container( 
    width: double.infinity,
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color:  Colors.black,
      border: Border.all(color: Colors.white, width: 1.5),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [ 
        const Text(  
          'LIVE HUB TELEMETRY',
          style: TextStyle(
            color: Colors.white,
            fontSize: 13,
            letterSpacing: 1.4,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 18),
        Expanded(  
          child: LayoutBuilder(
            builder: (context, constraints) {  
              final isWide = constraints.maxWidth > 650;
              return GridView.count( 
                crossAxisCount: isWide ? 3: 1,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: isWide ? 1.6 : 3.5,
                children:[
                  _buildMetricCard(
                    icon: Icons.bluetooth_connected,
                    label: 'CONNECTED SPEAKERS',
                    value: '3',
                    detail: 'All endpoints synchronized',
                  ),
                  _buildMetricCard(
                    icon: Icons.battery_charging_full,
                    label: 'AVERAGE BATTERY',
                    value: '82%',
                    detail: 'Optimal power reserve',
                  ),
                  _buildMetricCard( 
                    icon: Icons.network_check,
                    label: 'CONNECTION HEALTH',
                    value: 'EXCELLENT',
                    detail: 'Low-latency link active',
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 16),
              side: const BorderSide(color: Colors.white, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AnalyticsScreen(),
                ),
              );
            },
            icon: const Icon(Icons.insights, size: 18),
            label: const Text(
              'OPEN ANALYTICS CONSOLE',
              style: TextStyle(
                fontSize: 14,
                letterSpacing: 1,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    ),
  ),
),
    );
  }

  Widget _buildMetricCard({  
    required IconData icon,
    required String label,
    required String value,
    required String detail,
  }) {  
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey[900]!.withValues(alpha: 0.35),
        border: Border.all(color: Colors.white, width: 1.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column( 
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [ 
          Row(  
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
              label,  
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: 11,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w600,
              ),
              ),
              Icon(icon, color: Colors.white, size: 20),
            ],
          ),
          Text(
            value,
            style: const TextStyle(  
              color: Colors.white,
              fontSize: 28,
              letterSpacing: 1,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(  
            detail, 
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
