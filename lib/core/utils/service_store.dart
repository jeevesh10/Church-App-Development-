import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class ServiceRequest {
  final String id;
  final String title;
  final String serviceType;
  final String description;
  final DateTime date;
  final TimeOfDay time;
  final String status; // 'pending', 'approved', 'rejected', 'completed'
  final DateTime createdAt;

  ServiceRequest({
    required this.id,
    required this.title,
    required this.serviceType,
    required this.description,
    required this.date,
    required this.time,
    this.status = 'pending',
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'serviceType': serviceType,
      'description': description,
      'date': date.toIso8601String(),
      'time': '${time.hour}:${time.minute.toString().padLeft(2, '0')}',
      'status': status,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ServiceRequest.fromJson(Map<String, dynamic> json) {
    final timeParts = json['time'].split(':');
    return ServiceRequest(
      id: json['id'],
      title: json['title'],
      serviceType: json['serviceType'],
      description: json['description'],
      date: DateTime.parse(json['date']),
      time: TimeOfDay(
        hour: int.parse(timeParts[0]),
        minute: int.parse(timeParts[1]),
      ),
      status: json['status'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  // Convert to calendar event format
  Map<String, dynamic> toCalendarEvent() {
    final eventDateTime = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    
    return {
      'id': id,
      'title': '$serviceType Service - $title',
      'description': description,
      'date': eventDateTime,
      'type': 'service',
      'status': status,
    };
  }
}

class ServiceStore extends ChangeNotifier {
  static ServiceStore? _instance;
  static ServiceStore get instance => _instance ??= ServiceStore._();
  
  ServiceStore._();

  final ValueNotifier<int> notifier = ValueNotifier<int>(0);
  List<ServiceRequest> _services = [];

  List<ServiceRequest> get services => List.unmodifiable(_services);

  // Get services by status
  List<ServiceRequest> getPendingServices() {
    return _services.where((service) => service.status == 'pending').toList();
  }

  List<ServiceRequest> getApprovedServices() {
    return _services.where((service) => service.status == 'approved').toList();
  }

  List<ServiceRequest> getCompletedServices() {
    return _services.where((service) => service.status == 'completed').toList();
  }

  // Get upcoming services (approved and not completed)
  List<ServiceRequest> getUpcomingServices() {
    final now = DateTime.now();
    return _services.where((service) {
      return service.status == 'approved' && 
             service.date.isAfter(now) &&
             service.status != 'completed';
    }).toList();
  }

  // Get today's services
  List<ServiceRequest> getTodayServices() {
    final today = DateTime.now();
    return _services.where((service) {
      return service.date.year == today.year &&
             service.date.month == today.month &&
             service.date.day == today.day;
    }).toList();
  }

  // Add a new service request
  void addServiceRequest(ServiceRequest service) {
    _services.add(service);
    _saveServices();
    notifier.value++;
    notifyListeners();
  }

  // Update service status
  void updateServiceStatus(String serviceId, String newStatus) {
    final index = _services.indexWhere((service) => service.id == serviceId);
    if (index != -1) {
      _services[index] = ServiceRequest(
        id: _services[index].id,
        title: _services[index].title,
        serviceType: _services[index].serviceType,
        description: _services[index].description,
        date: _services[index].date,
        time: _services[index].time,
        status: newStatus,
        createdAt: _services[index].createdAt,
      );
      _saveServices();
      notifier.value++;
      notifyListeners();
    }
  }

  // Delete a service request
  void deleteServiceRequest(String serviceId) {
    _services.removeWhere((service) => service.id == serviceId);
    _saveServices();
    notifier.value++;
    notifyListeners();
  }

  // Load services from SharedPreferences
  Future<void> loadServices() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final servicesJson = prefs.getString('service_requests');
      if (servicesJson != null) {
        final List<dynamic> servicesList = json.decode(servicesJson);
        _services = servicesList
            .map((json) => ServiceRequest.fromJson(json))
            .toList();
        notifyListeners();
      }
    } catch (e) {
      print('Error loading services: $e');
    }
  }

  // Save services to SharedPreferences
  Future<void> _saveServices() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final servicesJson = json.encode(_services.map((service) => service.toJson()).toList());
      await prefs.setString('service_requests', servicesJson);
    } catch (e) {
      print('Error saving services: $e');
    }
  }

  // Initialize the store
  Future<void> initialize() async {
    await loadServices();
  }
}

