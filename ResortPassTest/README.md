# ResortPass Test

I've chosen to use TCA architecture. MVVM is quite popular and usually the default option when creating SwiftUI projects however, it is much less opinionated and can get more messy overtime as complexity grows. Given this app is planned to grow significantly and not be built fast and small or solo-developed, TCA feels like the appropriate choice. TCA is also nicer structurally more intuitive when it comes to testability and as a result robustness.

The one dependency I added was Kingfisher for image caching. I chose not to create a native implementation, I feel Kingfisher provides some additional features like placeholder transitions, progress indicator, and some other UI capabilities/nice-to-haves. It's also perfectly fine with what I need right now, no need to create more code and use up more time if I don't have to.

When it comes to organizing the networking code, I really how the Moya swift package (https://github.com/moya/moya) does this. It's built on Alamofire package and I don't really need Alamofire or Moya to create something like it, so I replicated the structure manually.

Things I'd do differently with more time:

- Better error handling and error messaging. There's a generic bad status code utilized when code is between 200 and 300. Using a proxy tool, I can test the API more to see what various inputs and outputs we can get. It would be nice to take a look at the backend for these particular codes or chat with the backend engineer. Trying to reverse engineer it to reveal all errors and states is my current avaiable option / limitation. Lat/lng being optional for example was not expected (Brooklyn, Florida search result).
- Implement retry mechanism. This can be helpful when someone is in a car for example and does not have an ideal networking environment, it may fail first if bad network and retry may succeed. This is more often helpful when there's authentication involved and access tokens expire.
- Usage of a Router and NavigationPath. Typically large apps have different tabs, deeplinks, and want the potential to pop to the home/root screen. NavigationPath is especially helpful for deeplinking and it can be nice to have for analytics purposes. Centralized Router is great for large apps that have various pages to navigate to, one place for all such navigation needs and enhances testability.
- Add pagination. This was not explicity mentioned so I didn't add it.
- Add a preview for each state. Helps ensure all UI states are evaluated after making modifications.
- Add more pragma marks. It's nice to have as a type of comment, it also helps ensure the purpose of a section of code is maintained that way and not mixed with code for other purpose. Given the app is expected to grow significantly, it would be beneficial to ensure these organizational standards are provided early on.
- Name things better. I'd like to spend more time considering the names of things. It can seem minor, but when everything is named intuitively, it can really help understand the system. There's a limitation here in that I don't have a full picture or vision of the entire system that would be created, so I'm not sure how best to name things.
- Test more thoroughly for accessibility. Not just voice over support, other accessibility considerations as well.
- Enhance the UI/UX.
  - Provide dynamic loading states/screens. I like to add "Skeleton" loading states with a shimmer affect, smoothly transitioning to the real data and layout whenever that appears. Of course, ultimately up to the designer.
  - Consider caching search results, to support something like a recent searches feature or hotels recently viewed.
  - Reconsider what data from the responses to specifically display to the user. Again, ultimately up to the designer.
  - Preload images before they appear on-screen, maybe always 2 images further below should always be loaded so user doesn't have to see the image loading state.
