import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:dpvcontrol_flutter/models/dpv_model.dart';

class SessionDetailScreen extends StatefulWidget {
  final DiveSession session;
  
  const SessionDetailScreen({
    Key? key,
    required this.session,
  }) : super(key: key);

  @override
  State<SessionDetailScreen> createState() => _SessionDetailScreenState();
}

class _SessionDetailScreenState extends State<SessionDetailScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }
  
  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMMM dd, yyyy');
    final timeFormat = DateFormat('HH:mm:ss');
    final durationMinutes = widget.session.endTime != null
        ? widget.session.endTime!.difference(widget.session.startTime).inMinutes
        : 0;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Session Details'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Overview'),
            Tab(text: 'Depth'),
            Tab(text: 'Speed'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOverviewTab(dateFormat, timeFormat, durationMinutes),
          _buildChartTab('Depth (m)', Colors.blue, (dataPoint) => dataPoint.depth),
          _buildChartTab('Speed (m/s)', Colors.green, (dataPoint) => dataPoint.speed),
        ],
      ),
    );
  }
  
  Widget _buildOverviewTab(
    DateFormat dateFormat,
    DateFormat timeFormat,
    int durationMinutes,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Session Information',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildInfoRow(
                    'Date',
                    dateFormat.format(widget.session.startTime),
                  ),
                  _buildInfoRow(
                    'Start Time',
                    timeFormat.format(widget.session.startTime),
                  ),
                  _buildInfoRow(
                    'End Time',
                    widget.session.endTime != null
                        ? timeFormat.format(widget.session.endTime!)
                        : 'N/A',
                  ),
                  _buildInfoRow(
                    'Duration',
                    '$durationMinutes minutes',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Performance Statistics',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildInfoRow(
                    'Maximum Depth',
                    '${widget.session.maxDepth.toStringAsFixed(1)} m',
                  ),
                  _buildInfoRow(
                    'Average Speed',
                    '${widget.session.avgSpeed.toStringAsFixed(1)} m/s',
                  ),
                  _buildInfoRow(
                    'Maximum Speed',
                    '${widget.session.maxSpeed.toStringAsFixed(1)} m/s',
                  ),
                  _buildInfoRow(
                    'Initial Battery',
                    '${widget.session.initialBattery.toStringAsFixed(1)}%',
                  ),
                  _buildInfoRow(
                    'Final Battery',
                    '${widget.session.finalBattery.toStringAsFixed(1)}%',
                  ),
                  _buildInfoRow(
                    'Battery Used',
                    '${(widget.session.initialBattery - widget.session.finalBattery).toStringAsFixed(1)}%',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey.shade700,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildChartTab(
    String title,
    Color color,
    double Function(SessionDataPoint) valueSelector,
  ) {
    if (widget.session.dataPoints.isEmpty) {
      return const Center(
        child: Text('No data available for this session'),
      );
    }
    
    // Extract data for the chart
    final List<FlSpot> spots = [];
    final startTime = widget.session.startTime.millisecondsSinceEpoch;
    
    for (int i = 0; i < widget.session.dataPoints.length; i++) {
      final point = widget.session.dataPoints[i];
      final timeOffset = (point.timestamp.millisecondsSinceEpoch - startTime) / 60000;
      spots.add(FlSpot(timeOffset, valueSelector(point)));
    }
    
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: true),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      getTitlesWidget: (value, meta) {
                        return Text('${value.toInt()} min');
                      },
                    ),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                borderData: FlBorderData(show: true),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: color,
                    barWidth: 3,
                    belowBarData: BarAreaData(
                      show: true,
                      color: color.withOpacity(0.2),
                    ),
                    dotData: const FlDotData(show: false),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
} 