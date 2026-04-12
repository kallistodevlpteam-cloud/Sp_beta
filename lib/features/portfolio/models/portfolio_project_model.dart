class PortfolioProject {
  final String id;
  final String title;
  final String description;
  final String type;
  final String location;
  final String client;
  final String budget;
  final String completionYear;
  final List<String> tags;
  final String imageUrl;
  final bool isPremium;

  final String? startDate;
  final String? endDate;

  PortfolioProject({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.location,
    required this.client,
    required this.budget,
    required this.completionYear,
    required this.tags,
    required this.imageUrl,
    this.startDate,
    this.endDate,
    this.isPremium = false,
  });

  // Mock data generator for consistency
  static List<PortfolioProject> getMockProjects() {
    return [
      PortfolioProject(
        id: '1',
        title: 'Skyline Apartments',
        description: 'Skyline Apartments is a premium residential project located in Kochi. The project includes luxury apartments with modern architecture, smart amenities, and sustainable construction.',
        type: 'Residential',
        location: 'Trivandrum, Kerala',
        client: 'Amith Patel',
        budget: '₹65,00,000',
        completionYear: '2024 (Completed)',
        tags: ['Structure', 'MEP', 'Facade'],
        imageUrl: 'https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?auto=format&fit=crop&q=80&w=800',
        isPremium: true,
      ),
      PortfolioProject(
        id: '2',
        title: 'Emerald Towers',
        description: 'A commercial office space designed for high-end tech firms with glass facade and open-concept interiors.',
        type: 'Commercial',
        location: 'Kochi, Kerala',
        client: 'Rajesh Nair',
        budget: '₹1,20,00,000',
        completionYear: '2023',
        tags: ['Glass Facade', 'Interior'],
        imageUrl: 'https://images.unsplash.com/photo-1497366216548-37526070297c?auto=format&fit=crop&q=80&w=800',
        isPremium: true,
      ),
      // Add more as needed...
    ];
  }
}
