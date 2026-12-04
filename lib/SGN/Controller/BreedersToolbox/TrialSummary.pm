
package SGN::Controller::BreedersToolbox::Trial::TrialSummary;

use Moose;
use URI::FromHash 'uri';


BEGIN { extends 'Catalyst::Controller'; }


sub trial_summary_input :Path('/tools/trial/summary/list') Args(0) {
    my $self = shift;
    my $c = shift;
    my $year = $c->req->param('year');
    my $breeding_program_id = $c->req->param('breeding_program_id');
    my $schema = $c->dbic_schema("Bio::Chado::Schema");

    if (! $c->user) {
	   $c->res->redirect(uri( path => '/user/login', query => { goto_url => $c->req->uri->path_query } ) );
	   return;
    }

    # Get breeding programs
    my $projects = CXGN::BreedersToolbox::Projects->new({ schema=> $schema });
    my $breeding_programs = $projects->get_breeding_programs();

    my %bp_hash;
    foreach my $bp (@$breeding_programs) {
        $bp_hash{$bp->[0]} = {
            breeding_program_id => $bp->[0],
            breeding_program_name => $bp->[1]
        };
    }

    # Get experiments
    my $experiments = CXGN::Trial::Folder->get_trial_folders($schema, 1);
    my %exp_hash;
    foreach my $exp (@$experiments) {
        $exp_hash{$exp->{id}} = {
            breeding_program_id => $exp->{breeding_program_id},
            breeding_program_name => $exp->{breeding_program_name},
            experiment_id => $exp->{id},
            experiment_name => $exp->{name}
        };
    }

    # Set experiments and breeding programs
    $c->stash->{experiments} = [ values %exp_hash ];
    $c->stash->{breeding_programs} = [ values %bp_hash ];

    # Set pre-selected year and breeding program
    $c->stash->{year} = $year;
    $c->stash->{breeding_program_id} = $breeding_program_id;

    $c->stash->{template} = '/tools/trial_summary/index.mas';
}

sub trial_summary_results :Path('/tools/trial/summary/results') Args(0) {
    my $self = shift;
    my $c = shift;

    my $trials_string = $c->req->param("trial_ids");
    my $traits_string = $c->req->param("trait_ids");

    if (! $c->user) {
       $c->res->redirect(uri( path => '/user/login', query => { goto_url => $c->req->uri->path_query } ) );
       return;
    }

    $c->stash->{trials_string} = $trials_string;
    $c->stash->{traits_string} = $traits_string;
    $c->stash->{template} = '/tools/trial_summary/results.mas';
}

1;
