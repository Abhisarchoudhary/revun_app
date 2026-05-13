part of '../your_tour_view.dart';

class CalendarMapWidget extends StatefulWidget {
  const CalendarMapWidget({super.key});

  @override
  State<CalendarMapWidget> createState() => _CalendarMapWidgetState();
}

class _CalendarMapWidgetState extends State<CalendarMapWidget> {
  @override
  void initState() {
    context.read<YourTourCubit>().updateMapMarkers();
    super.initState();
  }

  @override
  void didUpdateWidget(covariant CalendarMapWidget oldWidget) {
    context.read<YourTourCubit>().updateMapMarkers();
    super.didUpdateWidget(oldWidget);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<YourTourCubit, YourTourState>(
      listenWhen:
          (previous, current) =>
              previous.tourAndTaskResponse != current.tourAndTaskResponse,
      listener: (context, state) {
        context.read<YourTourCubit>().updateMapMarkers();
      },
      builder: (context, state) {
        return GoogleMap(
          mapType: MapType.normal,
          initialCameraPosition: CameraPosition(
            target: LatLng(43.6480, -79.3850),
            zoom: 15, // Increased zoom for better visibility
          ),
          onCameraMove: (position) {
            context.read<YourTourCubit>().resetCurrentLocation(position);
          },
          onTap: (_) {
            context.read<YourTourCubit>().selectTourMarker(null);
          },
          onMapCreated: (controller) {
            context.read<YourTourCubit>().setMapController(controller);
            context.read<YourTourCubit>().onCurrentLocationSelected();
          },
          markers: state.mapMarkers,
          compassEnabled: true,
          myLocationEnabled: true,
          zoomControlsEnabled: true,
          mapToolbarEnabled: false,
          myLocationButtonEnabled: false,
        );
      },
    );
  }
}
