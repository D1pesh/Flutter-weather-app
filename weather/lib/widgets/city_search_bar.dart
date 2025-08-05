import 'package:flutter/material.dart';

class CitySearchBar extends StatefulWidget {
  final Function(String) onSearch;
  final List<String> recentSearches;
  final VoidCallback? onLocationTap;

  const CitySearchBar({
    Key? key,
    required this.onSearch,
    this.recentSearches = const [],
    this.onLocationTap,
  }) : super(key: key);

  @override
  State<CitySearchBar> createState() => _CitySearchBarState();
}

class _CitySearchBarState extends State<CitySearchBar> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _performSearch() {
    final query = _controller.text.trim();
    if (query.isNotEmpty) {
      widget.onSearch(query);
      _controller.clear();
      _focusNode.unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  decoration: InputDecoration(
                    hintText: 'Search for a city...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _controller.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _controller.clear();
                              setState(() {});
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Theme.of(context).colorScheme.surface,
                  ),
                  onChanged: (value) => setState(() {}),
                  onSubmitted: (_) => _performSearch(),
                ),
              ),
              if (widget.onLocationTap != null) ...[
                const SizedBox(width: 8),
                IconButton(
                  onPressed: widget.onLocationTap,
                  icon: const Icon(Icons.my_location),
                  style: IconButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (widget.recentSearches.isNotEmpty)
          Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: widget.recentSearches.length,
              itemBuilder: (context, index) {
                final city = widget.recentSearches[index];
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ActionChip(
                    label: Text(city),
                    onPressed: () => widget.onSearch(city),
                    avatar: const Icon(Icons.history, size: 16),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
} 