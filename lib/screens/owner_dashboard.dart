
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'manage_bookings.dart';
import 'property_analytics.dart';
import 'properties.dart';
import 'rental_requests.dart';
import 'owner_profile.dart';
import 'add_property.dart';
import '../resources/imagescreen.dart';

class ownerdashboard extends StatefulWidget {
  const ownerdashboard({super.key});

  @override
  State<ownerdashboard> createState() => _ownerdashboardState();
}

class _ownerdashboardState extends State<ownerdashboard> {
  int _selectedIndex = 0;

  final Color primaryColor = const Color(0xFF2563EB);
  final Color borderColor = const Color(0xFF6B7280);
  final Color textColor = const Color(0xFF111827);
  final Color secondaryColor = const Color(0xFF6B7280);
  final Color lightBlueColor = const Color(0xFFDBEAFE);

  // ================= HEADER =================

  Widget _buildHeader() {
    final user = FirebaseAuth.instance.currentUser;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          ClipOval(
            child: Image.asset(
              owner,
              width: 48,
              height: 48,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),

          Expanded(
            child: user == null
                ? const Text(
                    'Hello, Owner',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF111827),
                    ),
                  )
                : StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                    stream: FirebaseFirestore.instance
                        .collection('owners')
                        .doc(user.uid)
                        .snapshots(),
                    
builder: (context, snapshot) {
  if (snapshot.connectionState == ConnectionState.waiting) {
    return const Text('Loading owner details...');
  }

  if (snapshot.hasError) {
    return Text('Firestore Error: ${snapshot.error}');
  }

  if (!snapshot.hasData || !snapshot.data!.exists) {
    return Text('Owner document not found: ${user.uid}');
  }

  final data = snapshot.data!.data();

  if (data == null) {
    return const Text('Owner data is empty');
  }

  final ownerName = data['fullName']?.toString() ?? 'Name not found';

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Hello, $ownerName',
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
          color: Color(0xFF111827),
        ),
      ),
      const SizedBox(height: 3),
      const Text(
        'Manage your properties easily',
        style: TextStyle(
          fontSize: 14,
          color: Color(0xFF6B7280),
        ),
      ),
    ],
  );
},

                  ),
          ),

          Stack(
            children: [
              Icon(
                Icons.notifications_none,
                color: primaryColor,
                size: 29,
              ),
              Positioned(
                right: 2,
                top: 1,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: Color(0xFFEF4444),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }


  // ================= STAT CARD =================

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 3,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: primaryColor,
            size: 25,
          ),
          const SizedBox(height: 9),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF6B7280),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }


  // ================= DYNAMIC PROPERTY STATS =================

  Widget _buildPropertyStats() {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Text('Please login first');
    }

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('properties')
          .where('ownerId', isEqualTo: user.uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Text('Error: ${snapshot.error}');
        }

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final propertyList = snapshot.data!.docs;

        final total = propertyList.length;

        final active = propertyList
            .where((doc) => doc.data()['status'] == 'Active')
            .length;

        return Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Total Properties',
                total.toString(),
                Icons.home_work_outlined,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatCard(
                'Active Listings',
                active.toString(),
                Icons.list_alt,
              ),
            ),
          ],
        );
      },
    );
  }


  // ================= MONTHLY EARNINGS =================

  

  // ================= DYNAMIC BOOKING STATS =================

  Widget _buildBookingStats() {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return _buildStatCard(
        'Bookings',
        '0',
        Icons.calendar_month_outlined,
      );
    }

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('booking')
          .where('ownerId', isEqualTo: user.uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _buildStatCard(
            'Bookings',
            'Error',
            Icons.calendar_month_outlined,
          );
        }

        if (!snapshot.hasData) {
          return _buildStatCard(
            'Bookings',
            '...',
            Icons.calendar_month_outlined,
          );
        }

        final totalBookings = snapshot.data!.docs.length;

        return _buildStatCard(
          'Bookings',
          totalBookings.toString(),
          Icons.calendar_month_outlined,
        );
      },
    );
  }

  // ================= DYNAMIC VIEWS =================

Widget _buildViewsStats() {
  final user = FirebaseAuth.instance.currentUser;

  if (user == null) {
    return _buildStatCard(
      'Views',
      '0',
      Icons.visibility_outlined,
    );
  }

  return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
    stream: FirebaseFirestore.instance
        .collection('properties')
        .where('ownerId', isEqualTo: user.uid)
        .snapshots(),
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return _buildStatCard(
          'Views',
          'Error',
          Icons.visibility_outlined,
        );
      }

      if (!snapshot.hasData) {
        return _buildStatCard(
          'Views',
          '...',
          Icons.visibility_outlined,
        );
      }

      int totalViews = 0;

      for (var doc in snapshot.data!.docs) {
        final views = doc.data()['views'];

        if (views is num) {
          totalViews += views.toInt();
        }
      }

      return _buildStatCard(
        'Views',
        totalViews.toString(),
        Icons.visibility_outlined,
      );
    },
  );
}

// ================= DYNAMIC EXPECTED MONTHLY RENT =================

Widget _buildEarningsCard() {
  final user = FirebaseAuth.instance.currentUser;

  if (user == null) {
    return _buildStatCard(
      'Expected Monthly Rent',
      '₹0',
      Icons.currency_rupee,
    );
  }

  return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
    stream: FirebaseFirestore.instance
        .collection('booking')
        .where('ownerId', isEqualTo: user.uid)
        .snapshots(),
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return _buildStatCard(
          'Expected Monthly Rent',
          'Error',
          Icons.currency_rupee,
        );
      }

      if (!snapshot.hasData) {
        return _buildStatCard(
          'Expected Monthly Rent',
          '...',
          Icons.currency_rupee,
        );
      }

      double totalRent = 0;

      for (var doc in snapshot.data!.docs) {
        final data = doc.data();
        final status = data['status']?.toString();

        if (status != 'Rejected' && status != 'Cancelled') {
          final rent = data['rent'];

          if (rent is num) {
            totalRent += rent.toDouble();
          }
        }
      }

      return _buildStatCard(
        'Expected Monthly Rent',
        '₹${totalRent.toStringAsFixed(0)}',
        Icons.currency_rupee,
      );
    },
  );
}

  // ================= QUICK ACTION =================

  Widget _buildQuickAction(
    String title,
    IconData icon,
    int badge,
  ) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (title == 'Add Property') {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const addproperty(),
              ),
            );
          } else if (title == 'Manage') {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const properties(),
              ),
            );
          } else if (title == 'Requests') {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const rentalrequests(),
              ),
            );
          } else if (title == 'Analytics') {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const propertyanalytics(),
              ),
            );
          }
        },
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 65,
                  height: 65,
                  decoration: BoxDecoration(
                    color: title == 'Add Property'
                        ? primaryColor
                        : lightBlueColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(
                    icon,
                    size: 27,
                    color: title == 'Add Property'
                        ? Colors.white
                        : primaryColor,
                  ),
                ),
                if (badge > 0)
                  Positioned(
                    right: -3,
                    top: -4,
                    child: Container(
                      width: 23,
                      height: 23,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEF4444),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white,
                          width: 2,
                        ),
                      ),
                      child: Text(
                        '$badge',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              title,
              maxLines: 1,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Color(0xFF111827),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= TOP PROPERTY =================

 Widget _buildPropertyCard() {
  final user = FirebaseAuth.instance.currentUser;

  if (user == null) {
    return const Text('Please login to view properties.');
  }

  return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
    stream: FirebaseFirestore.instance
        .collection('properties')
        .where('ownerId', isEqualTo: user.uid)
        .snapshots(),
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Center(child: CircularProgressIndicator());
      }

      if (snapshot.hasError) {
        return const Text('Something went wrong.');
      }

      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
        return const Text('No properties added yet.');
      }

      final docs = snapshot.data!.docs.toList();

      docs.sort((a, b) {
        final viewsA = (a.data()['views'] as num?) ?? 0;
        final viewsB = (b.data()['views'] as num?) ?? 0;
        return viewsB.compareTo(viewsA);
      });

      final property = docs.first.data();

      final propertyName =
          property['propertyName']?.toString() ?? 'Property';
      final rent = property['rent'] ?? 0;
      final location = property['location']?.toString() ?? 'Not available';
      final views = property['views'] ?? 0;
      final rating = property['rating'] ?? 0;
      final status = property['status']?.toString() ?? 'Available';

      return Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Image(
                  image: AssetImage(property1),
                  width: double.infinity,
                  height: 235,
                  fit: BoxFit.cover,
                ),
                Positioned(
                  right: 15,
                  top: 20,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: primaryColor,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Text(
                      status,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          propertyName,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF111827),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: '₹$rent',
                              style: const TextStyle(
                                color: Color(0xFF2563EB),
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const TextSpan(
                              text: '/mo',
                              style: TextStyle(
                                color: Color(0xFF6B7280),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 17,
                        color: Color(0xFF6B7280),
                      ),
                      const SizedBox(width: 3),
                      Text(
                        location,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Divider(color: borderColor),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.visibility_outlined,
                        size: 17,
                        color: Color(0xFF6B7280),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '$views views',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                      const SizedBox(width: 20),
                      const Icon(
                        Icons.star_border,
                        size: 18,
                        color: Color(0xFF6B7280),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$rating rating',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}
  // ================= SECTION HEADING =================

  Widget _buildSectionHeading(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 21,
        fontWeight: FontWeight.bold,
        color: textColor,
      ),
    );
  }

  // ================= PENDING REQUEST =================

 Widget _buildPendingRequest() {
  final user = FirebaseAuth.instance.currentUser;

  if (user == null) {
    return const Text('Please login to view requests.');
  }

  return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
    stream: FirebaseFirestore.instance
        .collection('booking')
        .where('ownerId', isEqualTo: user.uid)
        .snapshots(),
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Center(child: CircularProgressIndicator());
      }

      if (snapshot.hasError) {
        return const Text('Something went wrong.');
      }

      if (!snapshot.hasData) {
        return const Text('No requests available.');
      }

      final pendingRequests = snapshot.data!.docs.where((doc) {
        return doc.data()['status']?.toString().toLowerCase() == 'pending';
      }).toList();

      if (pendingRequests.isEmpty) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
          ),
          child: const Center(
            child: Text(
              'No pending requests.',
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF6B7280),
              ),
            ),
          ),
        );
      }

      final request = pendingRequests.first.data();

      final customerName =
          request['customerName']?.toString() ?? 'Customer';

      final rent = request['rent'] ?? 0;

      String requestDate = 'Date not available';

      if (request['createdAt'] is Timestamp) {
        final date = (request['createdAt'] as Timestamp).toDate();

        const months = [
          'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
          'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
        ];

        requestDate = '${date.day} ${months[date.month - 1]} ${date.year}';
      }

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ClipOval(
                  child: Image.asset(
                    rentalProfile,
                    width: 48,
                    height: 48,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        customerName,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF111827),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        requestDate,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 5),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: const Text(
                    'PENDING',
                    style: TextStyle(
                      color: Color(0xFF92400E),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Monthly Rent: ₹$rent',
              style: const TextStyle(
                fontSize: 15,
                height: 1.5,
                color: Color(0xFF6B7280),
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const rentalrequests(),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'View Details',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

  // ================= REVENUE GROWTH =================

  Widget _buildRevenueCard() {
  final user = FirebaseAuth.instance.currentUser;

  if (user == null) {
    return const Text('Please login to view booking data.');
  }

  return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
    stream: FirebaseFirestore.instance
        .collection('booking')
        .where('ownerId', isEqualTo: user.uid)
        .snapshots(),
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Center(child: CircularProgressIndicator());
      }

      if (snapshot.hasError) {
        return const Text('Unable to load booking data.');
      }

      final now = DateTime.now();

      // Last 6 months na booking rent
      final monthlyRent = List<double>.filled(6, 0);

      if (snapshot.hasData) {
        for (final doc in snapshot.data!.docs) {
          final data = doc.data();

          final status = data['status']?.toString().toLowerCase();

          if (status == 'rejected' || status == 'cancelled') {
            continue;
          }

          if (data['createdAt'] is! Timestamp) {
            continue;
          }

          final date = (data['createdAt'] as Timestamp).toDate();

          final monthDifference =
              (now.year * 12 + now.month) -
              (date.year * 12 + date.month);

          if (monthDifference >= 0 && monthDifference < 6) {
            final index = 5 - monthDifference;
            final rent = data['rent'];

            if (rent is num) {
              monthlyRent[index] += rent.toDouble();
            }
          }
        }
      }

      final maxRent = monthlyRent.reduce(
        (a, b) => a > b ? a : b,
      );

      final totalRent = monthlyRent.reduce((a, b) => a + b);

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF0F172A),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.10),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Expanded(
                  child: Text(
                    'Booking Rent Trend',
                    style: TextStyle(
                      color: Color(0xFFFFFFFF),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(
                  Icons.trending_up,
                  color: Color(0xFFDBEAFE),
                  size: 26,
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 105,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: monthlyRent.map((rent) {
                  final height = maxRent == 0
                      ? 8.0
                      : 20 + (rent / maxRent) * 85.0;

                  return _buildChartBar(height);
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Total booking rent: ₹${totalRent.toStringAsFixed(0)}',
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFFDBEAFE),
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'Estimated value from booking requests, not collected payments.',
              style: TextStyle(
                fontSize: 11,
                color: Color(0xFF9CA3AF),
              ),
            ),
          ],
        ),
      );
    },
  );
}

Widget _buildChartBar(double height) {
  return Expanded(
    child: Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      height: height,
      decoration: BoxDecoration(
        color: primaryColor,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(3),
        ),
      ),
    ),
  );
}

  // ================= RECENT PAYMENTS =================

  Widget _buildPayment(
    String name,
    String amount,
    String date,
    String property,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 17,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: lightBlueColor,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.payments_outlined,
              color: primaryColor,
              size: 28,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  property,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                amount,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF111827),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Paid • $date',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2563EB),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

// ================= DASHBOARD =================

Widget _buildDashboard() {
  return SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 25),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(),

        const SizedBox(height: 20),

        // DYNAMIC PROPERTY STATS
        _buildPropertyStats(),

        const SizedBox(height: 16),

        _buildEarningsCard(),

        const SizedBox(height: 16),

        Row(
  children: [
    Expanded(
      child: _buildBookingStats(),
    ),
    const SizedBox(width: 16),
    Expanded(
  child: _buildViewsStats(),
),
  ],
),

        const SizedBox(height: 24),

        _buildSectionHeading('Quick Actions'),

        const SizedBox(height: 16),

        Row(
          children: [
            _buildQuickAction(
              'Add Property',
              Icons.add_circle_outline,
              0,
            ),
            _buildQuickAction(
              'Manage',
              Icons.settings_outlined,
              0,
            ),
            _buildQuickAction(
              'Requests',
              Icons.assignment_ind_outlined,
              0,            ),
            _buildQuickAction(
              'Analytics',
              Icons.analytics_outlined,
              0,
            ),
          ],
        ),

        const SizedBox(height: 30),

        _buildSectionHeading('Top Performing Property'),

        const SizedBox(height: 15),

        _buildPropertyCard(),

        const SizedBox(height: 25),

        Row(
          children: [
            Expanded(
              child: _buildSectionHeading('Pending Requests'),
            ),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const rentalrequests(),
                  ),
                );
              },
              child: Text(
                'View All',
                style: TextStyle(
                  color: primaryColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 15),

        _buildPendingRequest(),

        const SizedBox(height: 22),

        _buildRevenueCard(),

        const SizedBox(height: 24),

        _buildSectionHeading('Recent Booking Requests'),

        const SizedBox(height: 15),

        
StreamBuilder<QuerySnapshot>(
  stream: FirebaseFirestore.instance
      .collection('booking')
      .where(
        'ownerId',
        isEqualTo: FirebaseAuth.instance.currentUser!.uid,
      )
      .snapshots(),
  builder: (context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Center(child: CircularProgressIndicator());
    }

    if (snapshot.hasError) {
      return const Text('Unable to load booking requests');
    }

    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
      return const Text('No booking requests found');
    }

    final docs = snapshot.data!.docs.toList();

    docs.sort((a, b) {
      final dateA = (a.data() as Map<String, dynamic>)['createdAt'];
      final dateB = (b.data() as Map<String, dynamic>)['createdAt'];

      final timeA = dateA is Timestamp ? dateA : Timestamp(0, 0);
      final timeB = dateB is Timestamp ? dateB : Timestamp(0, 0);

      return timeB.compareTo(timeA);
    });

    return Column(
      children: docs.take(3).map((doc) {
        final data = doc.data() as Map<String, dynamic>;

      final name = data['customerName'] ?? 'Customer';
final rent = data['rent'] ?? 0;
final status = data['status'] ?? 'Pending';
final propertyId = data['propertyId']?.toString();

final createdAt = data['createdAt'];
final date = createdAt is Timestamp
    ? '${createdAt.toDate().day}/${createdAt.toDate().month}/${createdAt.toDate().year}'
    : 'Date unavailable';

       return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
  stream: propertyId == null || propertyId.isEmpty
      ? null
      : FirebaseFirestore.instance
          .collection('properties')
          .doc(propertyId)
          .snapshots(),
  builder: (context, propertySnapshot) {
    final propertyName =
        propertySnapshot.data?.data()?['propertyName']?.toString() ??
            'Property not available';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Icon(Icons.person_outline, color: primaryColor, size: 28),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name.toString(),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  propertyName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '₹$rent',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '$status • $date',
                style: TextStyle(
                  fontSize: 11,
                  color: secondaryColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  },
);
      }).toList(),
    );
  },
),

const SizedBox(height: 15),    

      ],
    ),
  );
}



  // ================= BOTTOM NAVIGATION =================

  Widget _buildBottomNavigation() {
    return BottomNavigationBar(
      currentIndex: _selectedIndex,
      type: BottomNavigationBarType.fixed,
      backgroundColor: Colors.white,
      selectedItemColor: primaryColor,
      unselectedItemColor: const Color(0xFF6B7280),
      selectedFontSize: 12,
      unselectedFontSize: 12,
      onTap: (index) {
        if (index == 0) {
          setState(() {
            _selectedIndex = 0;
          });
        } else if (index == 1) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const properties(),
            ),
          );
        } else if (index == 2) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const managebookings(),
            ),
          );
        } else if (index == 3) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const propertyanalytics(),
            ),
          );
        } else if (index == 4) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const ownerprofile(),
            ),
          );
        }
      },
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.dashboard_outlined),
          activeIcon: Icon(Icons.dashboard),
          label: 'Dashboard',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.home_work_outlined),
          activeIcon: Icon(Icons.home_work),
          label: 'Properties',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.calendar_month_outlined),
          activeIcon: Icon(Icons.calendar_month),
          label: 'Bookings',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.analytics_outlined),
          activeIcon: Icon(Icons.analytics),
          label: 'Analytics',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          activeIcon: Icon(Icons.person),
          label: 'Profile',
        ),
      ],
    );
  }

  // ================= BUILD =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: _buildDashboard(),
      ),
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }
}
