# ResortPass Mobile Developer Project
### Peter Galehouse (candidate)

# Project Overview

Total Time spent: ~14 hours (probably slower than my usual, as I am rusty)
Imported Kingfisher as an image fetcher/cache.  It's easy to use and does the job well.

I did not invent the ObservableViewModel piece, credit goes to Adam Govan.
It's a great tool/pattern and makes the state management for SwiftUI screens simple
It also takes care of the standard concurrency issues. 

I did the "SearchResult" Model by hand, but then used json4swift.com for "HotelResult" and its children.
Some massaging of the json and the model output was required, but json4swift was still way faster.
I haven't decided if it's fine to keep all of the Model files separate, or if they should be combined.
They can of course be sorted into sub-folders to reduce clutter when needed.
I would ideally like to review the Model(s) with someone more familiar with the data shapes
    
Vanilla MVVM
Simple problems have simple solutions.  We'll save the complex solutions for another time.
View creates it's own ViewModel, ViewModel does the intermediary work to procure/manipulate/whatever from the actual Models.

I typically call my Service Implementations Repositories.  They will often include cacheing behavior where appropriate.
Repositories of course have protocols in front to permit swapping for testing.  This isn't rocket science.
ServiceInjector is my very simple manual dependency injector solution.  Easy to upgrade/replace if needed.  
Logger is really just a placeholder for a real logging and/or analytics solution.  

I build some basic unit tests for the SearchViewModel.  Not comprehensive, but demonstrative of how to test with this architecture.

## Folder structure

**App** - holds app-centric files, like AppDelegate, the App itself, etc.  Didn't need it much this time.
**Features** - Screens and flows within the app, sorted into sub-folders. Keeps an individual feature mostly contained.
**Models** - dumb models, NOT ViewModels.  Data structures, etc, quite often generated items end up here
**Resources** - static images, media, whatever.  Not code.  Not really used in this project.
**Services** - things that do the non-visible work.  Usually network requests, library wrappers, things that fetch/send/log/process
**Shared** - the bucket for re-usable code bits, utility functions, etc. May get a sub-folder for design components

## Some Additional Issues to consider

Several problems with the data being returned were discovered.  I can only assume they are intentional for this exercise.

Specifically:
The Offers field in the hotel object was not defined in the json sample I was given 
rather than reverse engineer this field, which I don't need currently, this would be best resolved with a proper spec.

It was also possible to have null 'latitude' and 'longitude' in the SearchResult.  
This was not something that could be ignored for now, so I filtered those results.  

The Parent_id field returned by the search API was sometimes an Int, and sometimes a String
This could be resolved by using two different data fields in the model, or by converting the Int to a string.
Rather than decide now, I would first want to investigate this further with someone who knows the models better (and/or get a spec!)

I also felt that several of the fields could likely be converted to enums, but again, this would require a spec to do properly.

A classname collision in the Model required me to rename the 'Image' json object to be 'Image_1'.  'Image' itself is already an existing class.
This should have no long term consequences.  Name collisions happen.

## Things I would improve with more time:

### Networking code cleanup
There is often need for a networking layer (or middleware) to handle some of the request housekeeping
I didn't bother to build it this time, but typically it's added when you need authentication

### Theming and UI improvements
More UI attention, and a shared Theme setup would be good as well, but I pushed that aside as the architecture is the priority in this case.

## Amusing Side Note

### Security
Preliminary investigation suggested the search API might be vulnerable to SQL injection, but further prodding showed proper blocking behavior
> ' or 1=1 #

### Previous Applicants
It is trivial to examine the previous 14 applicants work for this position, given that their Github forks are easily referenced from the repo
I did not look at any of them until after completing my work
